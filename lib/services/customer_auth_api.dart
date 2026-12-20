import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
class CustomerAuthApi {
 CustomerAuthApi({http.Client? client,FlutterSecureStorage? storage,String? baseUrl})
 :_client=client??http.Client(),_storage=storage??const FlutterSecureStorage(),
 _baseUrl=(baseUrl??const String.fromEnvironment('MEALGO_API_BASE_URL',defaultValue:'http://10.0.2.2:3000/api/v1')).replaceFirst(RegExp(r'/+$'),'');
 final http.Client _client;final FlutterSecureStorage _storage;final String _baseUrl;
 static const _tokenKey='mealgo_customer_access_token';
 Future<String?> readToken()=>_storage.read(key:_tokenKey);
 Future<void> signOut()=>_storage.delete(key:_tokenKey);
 Future<Map<String,dynamic>> requestOtp({required String phoneE164,required bool signUp})=>
 _send('/auth/otp/request',{'phoneE164':phoneE164,'purpose':signUp?'sign_up':'sign_in'});
 Future<Map<String,dynamic>> verifyOtp({required String challengeId,required String code,String? fullName})async{
  final result=await _send('/auth/otp/verify',{'challengeId':challengeId,'code':code,if(fullName!=null&&fullName.trim().isNotEmpty)'fullName':fullName.trim()});
  final data=result['data'];if(data is! Map<String,dynamic>||data['accessToken'] is! String)throw const FormatException('Access token missing');
  final account=data['account'];if(account is! Map<String,dynamic>||account['role']!='customer')throw Exception('This account is not a customer account. Use the correct MealGo app.');
  await _storage.write(key:_tokenKey,value:data['accessToken'] as String);return data;
 }
 Future<Map<String,dynamic>> _send(String path,Map<String,dynamic> body)async{
  final response=await _client.post(Uri.parse('$_baseUrl$path'),headers:{'Accept':'application/json','Content-Type':'application/json'},body:jsonEncode(body)).timeout(const Duration(seconds:15));
  final decoded=response.body.isEmpty?<String,dynamic>{}:jsonDecode(response.body);
  if(response.statusCode<200||response.statusCode>=300){final message=decoded is Map<String,dynamic>?decoded['message']:null;throw Exception(message is String?message:'Authentication request failed');}
  if(decoded is! Map<String,dynamic>)throw const FormatException('Unexpected authentication response');return decoded;
 }
 void close()=>_client.close();
}
