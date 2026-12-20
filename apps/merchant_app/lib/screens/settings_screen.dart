import 'package:flutter/material.dart';
import '../services/merchant_api.dart';
import 'packaging_request_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState()=>_SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen>{
 late Future<Map<String,dynamic>> profile;
 bool saving=false;
 @override void initState(){super.initState();profile=MerchantApi.instance.profile();}
 Future<void> reload()async{setState(()=>profile=MerchantApi.instance.profile());await profile;}
 Future<void> editProfile(Map<String,dynamic> merchant)async{
  final name=TextEditingController(text:merchant['displayName']?.toString()??'');
  final description=TextEditingController(text:merchant['description']?.toString()??'');
  final save=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
   title:const Text('Business profile'),
   content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
    TextField(controller:name,decoration:const InputDecoration(labelText:'Business name')),
    TextField(controller:description,maxLines:4,decoration:const InputDecoration(labelText:'Description')),
   ])),
   actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save'))],
  ));
  if(save==true){try{await MerchantApi.instance.updateProfile(displayName:name.text.trim(),description:description.text.trim());if(mounted)await reload();}
   catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}
  name.dispose();description.dispose();
 }
 Future<void> editHours(Map<String,dynamic> branch)async{
  final id=branch['id'].toString();
  try{
   final result=await MerchantApi.instance.branchHours(id);
   final existing=((result['data']?['hours'] as List?)??[]).cast<Map<String,dynamic>>();
   final days=['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'];
   final controllers=<int,List<TextEditingController>>{};
   final closed=<int,bool>{};
   for(var day=0;day<7;day++){
    final found=existing.where((v)=>v['weekday']==day).toList();
    final row=found.isEmpty?null:found.first;
    controllers[day]=[TextEditingController(text:row?['opensAt']?.toString()??'08:00'),TextEditingController(text:row?['closesAt']?.toString()??'22:00')];
    closed[day]=row?['isClosed']==true;
   }
   if(!mounted)return;
   final save=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
    title:Text('Opening hours · ${branch['name']}'),
    content:SizedBox(width:420,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
     for(var day=0;day<7;day++)Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      CheckboxListTile(dense:true,contentPadding:EdgeInsets.zero,value:closed[day],title:Text(days[day]),onChanged:(v)=>setDialog(()=>closed[day]=v??false)),
      if(!closed[day]!)Row(children:[
       Expanded(child:TextField(controller:controllers[day]![0],decoration:const InputDecoration(labelText:'Opens',hintText:'08:00'))),
       const SizedBox(width:8),
       Expanded(child:TextField(controller:controllers[day]![1],decoration:const InputDecoration(labelText:'Closes',hintText:'22:00'))),
      ]),
     ])),
    ]))),
    actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save hours'))],
   )));
   if(save==true){
    final values=List.generate(7,(day)=>{'weekday':day,'opensAt':controllers[day]![0].text.trim(),'closesAt':controllers[day]![1].text.trim(),'isClosed':closed[day]??false});
    await MerchantApi.instance.saveBranchHours(id,values);
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Opening hours saved.')));
   }
   for(final pair in controllers.values){pair[0].dispose();pair[1].dispose();}
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
 }
 Future<void> toggleBranch(String id,bool value)async{
  setState(()=>saving=true);
  try{await MerchantApi.instance.setBranchOpen(id,value);await reload();}
  catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  finally{if(mounted)setState(()=>saving=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Merchant settings'),actions:[IconButton(onPressed:reload,icon:const Icon(Icons.refresh))]),
  body:FutureBuilder<Map<String,dynamic>>(future:profile,builder:(context,s){
   if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
   if(s.hasError)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(s.error.toString()),FilledButton(onPressed:reload,child:const Text('Retry'))])));
   final data=(s.data?['data'] as Map<String,dynamic>?)??{};
   final merchant=(data['merchant'] as Map<String,dynamic>?)??{};
   final branches=((data['branches'] as List?)??[]).cast<Map<String,dynamic>>();
   return RefreshIndicator(onRefresh:reload,child:ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.storefront)),title:Text(merchant['displayName']?.toString()??'Merchant',style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('Verification: ${merchant['verificationStatus']??'unknown'}'),trailing:IconButton(onPressed:()=>editProfile(merchant),icon:const Icon(Icons.edit)))),
    if((merchant['description']??'').toString().isNotEmpty)Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Text(merchant['description'].toString())),
    const SizedBox(height:16),const Text('Branch availability',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
    const Text('Washa au zima kupokea oda kwa kila branch.'),
    if(branches.isEmpty)const ListTile(title:Text('No branches linked to this merchant account.')),
    ...branches.map((b)=>Card(child:Column(children:[SwitchListTile(
     value:b['isOpen']==true,onChanged:saving?null:(v)=>toggleBranch(b['id'].toString(),v),
     title:Text(b['name']?.toString()??'Branch'),subtitle:Text('${b['addressText']??''}'),
     secondary:const Icon(Icons.store_mall_directory_outlined),
    ),Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>editHours(b),icon:const Icon(Icons.schedule),label:const Text('Opening hours')))]))),
    const SizedBox(height:16),
    Card(child:ListTile(leading:const Icon(Icons.inventory_2_outlined,color:Color(0xFFFF6B4A)),title:const Text('MealGo packaging'),subtitle:const Text('Request branded packaging and view request status'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const PackagingRequestScreen())))),
    const SizedBox(height:12),
    const _PendingSetting(title:'Staff access',subtitle:'Staff permissions and invitations are not connected yet.'),
    const _PendingSetting(title:'Payouts',subtitle:'Payout ledger and settlement are not connected yet.'),
    const _PendingSetting(title:'Support',subtitle:'Contact and support tools are pending.'),
   ]));
  }),
 );
}
class _PendingSetting extends StatelessWidget{
 const _PendingSetting({required this.title,required this.subtitle});final String title,subtitle;
 @override Widget build(BuildContext context)=>Card(child:ListTile(leading:const Icon(Icons.info_outline),title:Text(title),subtitle:Text(subtitle)));
}
