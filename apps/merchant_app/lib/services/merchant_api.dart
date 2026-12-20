import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class MerchantApi {
  MerchantApi._();
  static final MerchantApi instance = MerchantApi._();
  static const _base = String.fromEnvironment('MEALGO_API_BASE_URL', defaultValue: 'http://10.0.2.2:3000/api/v1');
  static const _storage = FlutterSecureStorage();
  String? _challengeId;

  Future<void> requestLoginCode(String phone) async {
    final response = await http.post(Uri.parse('$_base/auth/otp/request'),
      headers: {'Content-Type':'application/json'},
      body: jsonEncode({'phoneE164':phone.trim(),'purpose':'sign_in'}));
    final body = _decode(response);
    _challengeId = body['data']?['challengeId'] as String?;
    if (_challengeId == null) throw Exception('OTP challenge was not returned by server');
  }

  Future<void> verifyLoginCode(String code) async {
    final challenge = _challengeId;
    if (challenge == null) throw Exception('Request a login code first');
    final response = await http.post(Uri.parse('$_base/auth/otp/verify'),
      headers: {'Content-Type':'application/json'},
      body: jsonEncode({'challengeId':challenge,'code':code.trim()}));
    final body = _decode(response);
    final data = body['data'] as Map<String,dynamic>?;
    if (data?['account']?['role'] != 'merchant') throw Exception('This account is not a Merchant account');
    final token = data?['accessToken'] as String?;
    if (token == null) throw Exception('Access token missing');
    await _storage.write(key:'mealgo_merchant_token',value:token);
    _challengeId = null;
  }

  Future<bool> hasSession() async => (await _storage.read(key:'mealgo_merchant_token')) != null;
  Future<void> signOut() async => _storage.delete(key:'mealgo_merchant_token');

  Future<List<Map<String,dynamic>>> packagingRequests() async {
    final body = await _get('/merchant/me/packaging-requests');
    return ((body['data'] as List?) ?? []).cast<Map<String,dynamic>>();
  }

  Future<Map<String,dynamic>> createPackagingRequest({
    required int paperBagsQty, required int mealBoxesQty,
    required int drinkCupsQty, String? merchantNote, String? branchId,
  }) async => _post('/merchant/me/packaging-requests', {
    'paperBagsQty': paperBagsQty,
    'mealBoxesQty': mealBoxesQty,
    'drinkCupsQty': drinkCupsQty,
    if (branchId != null && branchId.isNotEmpty) 'branchId': branchId,
    if (merchantNote != null && merchantNote.trim().isNotEmpty) 'merchantNote': merchantNote.trim(),
  });

  Future<List<Map<String,dynamic>>> orders() async {
    final body = await _get('/merchant/me/orders');
    return ((body['data'] as List?) ?? []).cast<Map<String,dynamic>>();
  }

  Future<Map<String,dynamic>> updateOrder(String id, String action) async =>
      _patch('/merchant/me/orders/$id/$action');



  Future<Map<String,dynamic>> branchHours(String id) => _get('/merchant/me/branches/$id/hours');
  Future<Map<String,dynamic>> saveBranchHours(String id,List<Map<String,dynamic>> hours) =>
      _putJson('/merchant/me/branches/$id/hours',{'hours':hours});

  Future<Map<String,dynamic>> profile() => _get('/merchant/me/profile');
  Future<Map<String,dynamic>> updateProfile({String? displayName,String? description}) =>
      _patchJson('/merchant/me/profile', {
        if(displayName!=null)'displayName':displayName,
        if(description!=null)'description':description,
      });
  Future<Map<String,dynamic>> setBranchOpen(String id,bool isOpen) =>
      _patchJson('/merchant/me/branches/$id/open',{'isOpen':isOpen});

  Future<List<Map<String,dynamic>>> branches() async {
    final body = await _get('/merchant/branches');
    return ((body['data'] as List?) ?? []).cast<Map<String,dynamic>>();
  }

  Future<List<Map<String,dynamic>>> meals() async {
    final body = await _get('/merchant/meals');
    return ((body['data'] as List?) ?? []).cast<Map<String,dynamic>>();
  }

  Future<Map<String,dynamic>> setMealAvailability(String id, bool available) async =>
      _patchJson('/merchant/meals/$id/availability', {'isAvailable': available});

  Future<Map<String,dynamic>> createMeal({required String branchId, required String name, required int priceTzs, String? description}) async =>
      _post('/merchant/meals', {'branchId':branchId,'name':name,'priceTzs':priceTzs,'description':description});

  Future<Map<String,dynamic>> updateMeal(String id, {required String name, required int priceTzs, String? description}) async =>
      _patchJson('/merchant/meals/$id', {'name':name,'priceTzs':priceTzs,'description':description});

  Future<Map<String,dynamic>> _get(String path) async {
    final token = await _storage.read(key:'mealgo_merchant_token');
    if (token == null) throw Exception('Please sign in again');
    final response = await http.get(Uri.parse('$_base$path'),headers:{'Authorization':'Bearer $token'});
    return _decode(response);
  }

  Future<Map<String,dynamic>> _post(String path, Map<String,dynamic> data) async {
    final token = await _storage.read(key:'mealgo_merchant_token');
    if (token == null) throw Exception('Please sign in again');
    final response = await http.post(Uri.parse('$_base$path'),headers:{'Authorization':'Bearer $token','Content-Type':'application/json'},body:jsonEncode(data));
    return _decode(response);
  }


  Future<Map<String,dynamic>> _putJson(String path,Map<String,dynamic> data) async {
    final token=await _storage.read(key:'mealgo_merchant_token');
    if(token==null)throw Exception('Please sign in again');
    final response=await http.put(Uri.parse('$_base$path'),headers:{'Authorization':'Bearer $token','Content-Type':'application/json'},body:jsonEncode(data));
    return _decode(response);
  }

  Future<Map<String,dynamic>> _patchJson(String path, Map<String,dynamic> data) async {
    final token = await _storage.read(key:'mealgo_merchant_token');
    if (token == null) throw Exception('Please sign in again');
    final response = await http.patch(Uri.parse('$_base$path'),headers:{'Authorization':'Bearer $token','Content-Type':'application/json'},body:jsonEncode(data));
    return _decode(response);
  }

  Future<Map<String,dynamic>> _patch(String path) async {
    final token = await _storage.read(key:'mealgo_merchant_token');
    if (token == null) throw Exception('Please sign in again');
    final response = await http.patch(Uri.parse('$_base$path'),headers:{'Authorization':'Bearer $token'});
    return _decode(response);
  }

  Map<String,dynamic> _decode(http.Response response) {
    final decoded = response.body.isEmpty ? <String,dynamic>{} : jsonDecode(response.body) as Map<String,dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded['message']?.toString() ?? 'API request failed (${response.statusCode})');
    }
    return decoded;
  }
}
