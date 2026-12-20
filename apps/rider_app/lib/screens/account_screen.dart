import 'package:flutter/material.dart';
import '../services/rider_api.dart';
import 'rider_auth_gate.dart';

class AccountScreen extends StatefulWidget{
 const AccountScreen({super.key});
 @override State<AccountScreen> createState()=>_AccountScreenState();
}
class _AccountScreenState extends State<AccountScreen>{
 late Future<Map<String,dynamic>> profile;
 @override void initState(){super.initState();profile=RiderApi.instance.get('/rider/me/profile');}
 Future<void> reload()async{setState(()=>profile=RiderApi.instance.get('/rider/me/profile'));}
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Rider account'),actions:[IconButton(onPressed:reload,icon:const Icon(Icons.refresh))]),
  body:FutureBuilder<Map<String,dynamic>>(future:profile,builder:(context,s){
   if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
   if(s.hasError)return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text(s.error.toString()),FilledButton(onPressed:reload,child:const Text('Retry'))]));
   final p=(s.data?['data'] as Map<String,dynamic>?)??{};
   return ListView(padding:const EdgeInsets.all(20),children:[
    const CircleAvatar(radius:38,child:Icon(Icons.delivery_dining,size:38)),
    const SizedBox(height:10),
    Center(child:Text(p['fullName']?.toString()??'MealGo Rider',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:20))),
    Center(child:Text(p['phoneE164']?.toString()??'')),
    const SizedBox(height:20),
    Card(child:Column(children:[
     ListTile(title:const Text('Verification'),trailing:Text(p['verificationStatus']?.toString()??'unknown')),
     ListTile(title:const Text('Transport'),trailing:Text(p['transportType']?.toString()??'Not set')),
     ListTile(title:const Text('Vehicle registration'),trailing:Text(p['vehicleRegistration']?.toString()??'Not set')),
     ListTile(title:const Text('Availability'),trailing:Text(p['isAvailable']==true?'Online':'Offline')),
    ])),
    const SizedBox(height:16),
    const Text('Your personal and vehicle details are managed by MealGo operations. Contact support to request changes.'),
    const SizedBox(height:16),
    FilledButton.icon(onPressed:()async{await RiderApi.instance.signOut();if(context.mounted)Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder:(_)=>const RiderAuthGate()),(_)=>false);},icon:const Icon(Icons.logout),label:const Text('Sign out')),
   ]);
  }),
 );
}
