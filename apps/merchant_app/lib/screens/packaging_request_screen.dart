import 'package:flutter/material.dart';
import '../services/merchant_api.dart';

class PackagingRequestScreen extends StatefulWidget {
  const PackagingRequestScreen({super.key});
  @override State<PackagingRequestScreen> createState()=>_PackagingRequestScreenState();
}
class _PackagingRequestScreenState extends State<PackagingRequestScreen>{
 int quantity=100;
 bool paperBags=true,mealBoxes=true,cups=false;
 bool loading=true,submitting=false;
 String? error,branchId;
 String merchantNote='';
 List<Map<String,dynamic>> requests=[],branches=[];
 final noteController=TextEditingController();
 @override void initState(){super.initState();load();}
 @override void dispose(){noteController.dispose();super.dispose();}
 Future<void> load()async{
  setState(()=>{});
  setState(()=>loading=true);error=null;
  try{
   final values=await Future.wait([MerchantApi.instance.packagingRequests(),MerchantApi.instance.branches()]);
   if(mounted)setState((){requests=values[0];branches=values[1];if(branchId!=null&&!branches.any((b)=>b['id'].toString()==branchId))branchId=null;});
  }catch(e){if(mounted)setState(()=>error=e.toString().replaceFirst('Exception: ',''));}
  finally{if(mounted)setState(()=>loading=false);}
 }
 Future<void> submit()async{
  if(!paperBags&&!mealBoxes&&!cups)return;
  setState(()=>submitting=true);
  try{
   await MerchantApi.instance.createPackagingRequest(
    paperBagsQty:paperBags?quantity:0,mealBoxesQty:mealBoxes?quantity:0,drinkCupsQty:cups?quantity:0,
    branchId:branchId,merchantNote:noteController.text.trim(),
   );
   if(!mounted)return;
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Packaging request sent to MealGo.')));
   noteController.clear();await load();
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Exception: ',''))));}
  finally{if(mounted)setState(()=>submitting=false);}
 }
 String statusLabel(String value)=>switch(value){
  'submitted'=>'Submitted','reviewing'=>'Under review','approved'=>'Approved','fulfilled'=>'Fulfilled','rejected'=>'Rejected','cancelled'=>'Cancelled',_=>value.replaceAll('_',' ')
 };
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('MealGo packaging'),actions:[IconButton(onPressed:loading?null:load,icon:const Icon(Icons.refresh))]),
  body:ListView(padding:const EdgeInsets.all(18),children:[
   const Text('Request branded packaging',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800)),
   const SizedBox(height:8),const Text('Chagua aina, idadi na branch inayohitaji vifungashio.'),
   const SizedBox(height:16),
   DropdownButtonFormField<String>(value:branchId??'',decoration:const InputDecoration(labelText:'Branch'),
    items:[const DropdownMenuItem(value:'',child:Text('All branches')), ...branches.map((b)=>DropdownMenuItem(value:b['id'].toString(),child:Text(b['name'].toString())))],
    onChanged:(v)=>setState(()=>branchId=(v==null||v.isEmpty)?null:v)),
   const SizedBox(height:12),const Text('Packaging types',style:TextStyle(fontWeight:FontWeight.bold)),
   CheckboxListTile(value:paperBags,onChanged:(v)=>setState(()=>paperBags=v??false),title:const Text('Paper carry bags')),
   CheckboxListTile(value:mealBoxes,onChanged:(v)=>setState(()=>mealBoxes=v??false),title:const Text('Meal boxes')),
   CheckboxListTile(value:cups,onChanged:(v)=>setState(()=>cups=v??false),title:const Text('Drink cups')),
   const Divider(),const Text('Quantity per selected type',style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:8),
   SegmentedButton<int>(segments:const [ButtonSegment(value:50,label:Text('50')),ButtonSegment(value:100,label:Text('100')),ButtonSegment(value:250,label:Text('250')),ButtonSegment(value:500,label:Text('500'))],selected:{quantity},onSelectionChanged:(v)=>setState(()=>quantity=v.first)),
   const SizedBox(height:12),TextField(controller:noteController,maxLines:2,decoration:const InputDecoration(labelText:'Note to MealGo (optional)')),
   const SizedBox(height:16),FilledButton(onPressed:submitting||(!paperBags&&!mealBoxes&&!cups)?null:submit,child:Text(submitting?'Sending…':'Submit packaging request')),
   const SizedBox(height:26),const Text('Request history',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800)),
   if(loading)const Padding(padding:EdgeInsets.all(18),child:Center(child:CircularProgressIndicator())),
   if(!loading&&error!=null)ListTile(leading:const Icon(Icons.cloud_off_outlined),title:Text(error!),trailing:TextButton(onPressed:load,child:const Text('Retry'))),
   if(!loading&&error==null&&requests.isEmpty)const Padding(padding:EdgeInsets.symmetric(vertical:16),child:Text('No packaging requests yet.')),
   ...requests.map((r)=>Card(child:ListTile(title:Text(statusLabel('${r['status']??'submitted'}')),subtitle:Text('${r['branchName']??'All branches'} • Bags: ${r['paperBagsQty']??0} • Boxes: ${r['mealBoxesQty']??0} • Cups: ${r['drinkCupsQty']??0}'),trailing:const Icon(Icons.inventory_2_outlined)))),
  ]),
 );
}
