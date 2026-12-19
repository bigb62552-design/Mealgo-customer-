import 'package:flutter/material.dart';
import '../services/merchant_api.dart';
import 'merchant_shell.dart';

class MerchantAuthGate extends StatefulWidget {
  const MerchantAuthGate({super.key});
  @override State<MerchantAuthGate> createState()=>_MerchantAuthGateState();
}
class _MerchantAuthGateState extends State<MerchantAuthGate> {
  final phone=TextEditingController(), code=TextEditingController();
  bool requested=false, loading=false;
  String? error;
  Future<void> run(Future<void> Function() action) async {
    setState(()=>loading=true); try { await action(); if(mounted) setState(()=>error=null); }
    catch(e){if(mounted)setState(()=>error=e.toString().replaceFirst('Exception: ',''));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override void dispose(){phone.dispose();code.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>FutureBuilder<bool>(
    future:MerchantApi.instance.hasSession(),
    builder:(context,snapshot){
      if(snapshot.connectionState!=ConnectionState.done)return const Scaffold(body:Center(child:CircularProgressIndicator()));
      if(snapshot.data==true)return const MerchantShell();
      return Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        const Icon(Icons.restaurant,size:56),const SizedBox(height:16),
        const Text('MealGo Merchant',textAlign:TextAlign.center,style:TextStyle(fontSize:26,fontWeight:FontWeight.w900)),
        const SizedBox(height:8),const Text('Ingia kwa namba ya simu ya akaunti ya mfanyabiashara.',textAlign:TextAlign.center),
        const SizedBox(height:24),
        TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Phone number (+255...)',border:OutlineInputBorder())),
        if(requested)...[const SizedBox(height:12),TextField(controller:code,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'OTP code',border:OutlineInputBorder()))],
        if(error!=null)Padding(padding:const EdgeInsets.only(top:12),child:Text(error!,style:const TextStyle(color:Colors.red))),
        const SizedBox(height:16),
        FilledButton(onPressed:loading?null:()=>run(() async {
          if(!requested){await MerchantApi.instance.requestLoginCode(phone.text);setState(()=>requested=true);}
          else {await MerchantApi.instance.verifyLoginCode(code.text);if(mounted)setState((){});}
        }),child:Text(loading?'Tafadhali subiri':requested?'Thibitisha OTP':'Tuma OTP')),
        const SizedBox(height:8),const Text('OTP hutumwa na SMS provider iliyosanidiwa kwenye server.',textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:Colors.black54)),
      ])))));
    });
}
