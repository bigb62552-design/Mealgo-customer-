import 'package:flutter/material.dart';
import '../services/customer_auth_api.dart';
import '../state/cart_store.dart';
import 'app_shell.dart';
class CustomerAuthGate extends StatefulWidget{
 const CustomerAuthGate({super.key,required this.cartStore});final CartStore cartStore;
 @override State<CustomerAuthGate> createState()=>_CustomerAuthGateState();
}
class _CustomerAuthGateState extends State<CustomerAuthGate>{
 final api=CustomerAuthApi();String? token;bool loading=true;
 @override void initState(){super.initState();restore();}
 Future<void> restore()async{try{final value=await api.readToken();if(mounted)setState(()=>token=value);}catch(_){if(mounted)setState(()=>token=null);}finally{if(mounted)setState(()=>loading=false);}}
 Future<void> signOut()async{await api.signOut();widget.cartStore.clear();if(mounted)setState(()=>token=null);}
 @override Widget build(BuildContext context){
  if(loading)return const Scaffold(body:Center(child:CircularProgressIndicator()));
  if(token!=null)return AppShell(cartStore:widget.cartStore,accessToken:token!,onSignOut:signOut);
  return _CustomerLogin(api:api,onSignedIn:(value){setState(()=>token=value);});
 }
}
class _CustomerLogin extends StatefulWidget{
 const _CustomerLogin({required this.api,required this.onSignedIn});final CustomerAuthApi api;final ValueChanged<String> onSignedIn;
 @override State<_CustomerLogin> createState()=>_CustomerLoginState();
}
class _CustomerLoginState extends State<_CustomerLogin>{
 final phone=TextEditingController(),name=TextEditingController(),code=TextEditingController();
 bool signUp=false,sending=false;String? challenge,error;
 Future<void> request()async{setState(()=>sending=true);try{final r=await widget.api.requestOtp(phoneE164:phone.text.trim(),signUp:signUp);setState(()=>challenge=(r['data'] as Map<String,dynamic>)['challengeId'] as String);error=null;}catch(e){setState(()=>error=e.toString().replaceFirst('Exception: ',''));}finally{if(mounted)setState(()=>sending=false);}}
 Future<void> verify()async{setState(()=>sending=true);try{final r=await widget.api.verifyOtp(challengeId:challenge!,code:code.text.trim(),fullName:signUp?name.text:null);widget.onSignedIn((r['accessToken']??'') as String);}catch(e){setState(()=>error=e.toString().replaceFirst('Exception: ',''));}finally{if(mounted)setState(()=>sending=false);}}
 @override void dispose(){phone.dispose();name.dispose();code.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  const Icon(Icons.restaurant_menu,size:54,color:Color(0xFFFF6B4A)),const SizedBox(height:12),
  const Text('MealGo',textAlign:TextAlign.center,style:TextStyle(fontSize:32,fontWeight:FontWeight.w900)),
  const Text('Order food from restaurants near you',textAlign:TextAlign.center),const SizedBox(height:28),
  SegmentedButton<bool>(segments:const [ButtonSegment(value:false,label:Text('Sign in')),ButtonSegment(value:true,label:Text('Create account'))],selected:{signUp},onSelectionChanged:sending?null:(v)=>setState(()=>signUp=v.first)),
  if(signUp)...[const SizedBox(height:16),TextField(controller:name,decoration:const InputDecoration(labelText:'Full name'))],
  const SizedBox(height:16),TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Phone number (+255...)')),
  if(challenge!=null)...[const SizedBox(height:16),TextField(controller:code,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'6-digit verification code'))],
  if(error!=null)Padding(padding:const EdgeInsets.only(top:12),child:Text(error!,style:const TextStyle(color:Colors.red))),
  const SizedBox(height:20),FilledButton(onPressed:sending?null:(challenge==null?request:verify),child:Text(sending?'Please wait…':challenge==null?'Send verification code':'Verify and continue')),
  if(challenge!=null)TextButton(onPressed:sending?null:()=>setState(()=>challenge=null),child:const Text('Change phone number')),
  const SizedBox(height:10),const Text('SMS sign-in requires MealGo SMS provider configuration.',textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:Colors.black54)),
 ])))));
}
