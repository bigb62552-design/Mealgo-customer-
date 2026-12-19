import 'package:flutter/material.dart';
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Settings')),body:ListView(padding:const EdgeInsets.all(16),children:[
    const CircleAvatar(radius:32,backgroundColor:Color(0xFFFFE3DB),child:Icon(Icons.storefront,color:Color(0xFFFF6B4A),size:32)),
    const SizedBox(height:10),const Text('Demo Restaurant',textAlign:TextAlign.center,style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
    const Text('Merchant account preview',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54)),
    _item(Icons.store_outlined,'Business profile','Name, contacts and branch details'),
    _item(Icons.schedule,'Opening hours','Manage weekly availability'),
    _item(Icons.inventory_2_outlined,'MealGo packaging','Request branded packaging'),
    _item(Icons.groups_outlined,'Staff access','Manage authorized team members'),
    _item(Icons.account_balance_wallet_outlined,'Payouts','Settlement history and statements'),
    _item(Icons.help_outline,'Help and support','Get assistance from MealGo'),
    const Text('These are navigation placeholders until merchant services are implemented.',style:TextStyle(color:Colors.black54,fontSize:12)),
  ]));
  Widget _item(IconData icon,String title,String subtitle)=>Card(child:ListTile(leading:Icon(icon,color:const Color(0xFFFF6B4A)),title:Text(title),subtitle:Text(subtitle),trailing:const Icon(Icons.chevron_right),onTap:(){}));
}
