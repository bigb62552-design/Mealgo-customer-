import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
class AdminApi{
 AdminApi._();static final instance=AdminApi._();static const base=String.fromEnvironment('MEALGO_API_BASE_URL',defaultValue:'http://10.0.2.2:3000/api/v1');static const storage=FlutterSecureStorage();String? challenge;
 Future<void> requestCode(String phone)async{final r=await http.post(Uri.parse('$base/auth/otp/request'),headers:{'Content-Type':'application/json'},body:jsonEncode({'phoneE164':phone.trim(),'purpose':'sign_in'}));final b=decode(r);challenge=b['data']?['challengeId'] as String?;if(challenge==null)throw Exception('OTP challenge missing');}
 Future<void> verifyCode(String code)async{if(challenge==null)throw Exception('Request OTP first');final r=await http.post(Uri.parse('$base/auth/otp/verify'),headers:{'Content-Type':'application/json'},body:jsonEncode({'challengeId':challenge,'code':code.trim()}));final d=decode(r)['data'] as Map<String,dynamic>?;if(d?['account']?['role']!='admin')throw Exception('This account is not an Admin account');final token=d?['accessToken'] as String?;if(token==null)throw Exception('Access token missing');await storage.write(key:'mealgo_admin_token',value:token);challenge=null;}
 Future<bool> hasSession()async=>(await storage.read(key:'mealgo_admin_token'))!=null;Future<void> signOut()async=>storage.delete(key:'mealgo_admin_token');
 Future<Map<String,dynamic>> get(String path)async{final t=await storage.read(key:'mealgo_admin_token');if(t==null)throw Exception('Sign in again');return decode(await http.get(Uri.parse('$base$path'),headers:{'Authorization':'Bearer $t'}));}
 Future<Map<String,dynamic>> patch(String path,Map<String,dynamic> data) async {
  final t=await storage.read(key:'mealgo_admin_token');
  if(t==null)throw Exception('Sign in again');
  final r=await http.patch(Uri.parse('$base$path'),headers:{'Authorization':'Bearer $t','Content-Type':'application/json'},body:jsonEncode(data));
  return decode(r);
 }
 Map<String,dynamic> decode(http.Response r){final b=r.body.isEmpty?<String,dynamic>{}:jsonDecode(r.body) as Map<String,dynamic>;if(r.statusCode<200||r.statusCode>=300)throw Exception(b['message']?.toString()??'API error ${r.statusCode}');return b;}
}
