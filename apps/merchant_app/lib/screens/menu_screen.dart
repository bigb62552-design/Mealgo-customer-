import 'package:flutter/material.dart';
import '../services/merchant_api.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override State<MenuScreen> createState()=>_MenuScreenState();
}
class _MenuScreenState extends State<MenuScreen>{
 late Future<List<Map<String,dynamic>>> meals;
 bool busy=false;
 static const coral=Color(0xFFFF6B4A);
 @override void initState(){super.initState();meals=MerchantApi.instance.meals();}
 Future<void> reload()async{setState(()=>meals=MerchantApi.instance.meals());await meals;}
 Future<void> createMeal()async{
  final branches=await MerchantApi.instance.branches();
  if(!mounted)return;
  if(branches.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('No merchant branch is available yet.')));return;}
  final name=TextEditingController(),price=TextEditingController(),description=TextEditingController();
  String branchId=branches.first['id'].toString();
  final saved=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
   title:const Text('Add menu item'),
   content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
    DropdownButtonFormField<String>(value:branchId,decoration:const InputDecoration(labelText:'Branch'),items:branches.map((v)=>DropdownMenuItem(value:v['id'].toString(),child:Text(v['name'].toString()))).toList(),onChanged:(v){if(v!=null)setDialog(()=>branchId=v);}),
    TextField(controller:name,decoration:const InputDecoration(labelText:'Meal name')),
    TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Price (TZS)')),
    TextField(controller:description,maxLines:3,decoration:const InputDecoration(labelText:'Description')),
   ])),
   actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Create'))],
  )));
  if(saved!=true)return;
  try{await MerchantApi.instance.createMeal(branchId:branchId,name:name.text.trim(),priceTzs:int.parse(price.text.trim()),description:description.text.trim());if(mounted)await reload();}
  catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  finally{name.dispose();price.dispose();description.dispose();}
 }
 Future<void> editMeal(Map<String,dynamic> meal)async{
  final name=TextEditingController(text:meal['name']?.toString()??'');
  final price=TextEditingController(text:meal['priceTzs']?.toString()??'0');
  final description=TextEditingController(text:meal['description']?.toString()??'');
  final saved=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
   title:const Text('Edit menu item'),
   content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
    TextField(controller:name,decoration:const InputDecoration(labelText:'Meal name')),
    TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Price (TZS)')),
    TextField(controller:description,maxLines:3,decoration:const InputDecoration(labelText:'Description')),
   ])),
   actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save'))],
  ));
  if(saved==true){try{await MerchantApi.instance.updateMeal(meal['id'].toString(),name:name.text.trim(),priceTzs:int.parse(price.text.trim()),description:description.text.trim());if(mounted)await reload();}
   catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}
  name.dispose();price.dispose();description.dispose();
 }
 Future<void> toggle(Map<String,dynamic> meal,bool value)async{
  setState(()=>busy=true);
  try{await MerchantApi.instance.setMealAvailability(meal['id'].toString(),value);await reload();}
  catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Live menu'),actions:[IconButton(onPressed:createMeal,icon:const Icon(Icons.add)),IconButton(onPressed:reload,icon:const Icon(Icons.refresh))]),
  body:FutureBuilder<List<Map<String,dynamic>>>(future:meals,builder:(context,s){
   if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
   if(s.hasError)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(s.error.toString()),FilledButton(onPressed:reload,child:const Text('Retry'))])));
   final rows=s.data??[];
   return RefreshIndicator(onRefresh:reload,child:ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Manage meals, prices and availability. Changes are saved to MealGo.',style:TextStyle(color:Colors.black54)),
    const SizedBox(height:12),
    if(rows.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('Your menu is empty. Add a meal to start receiving orders.',textAlign:TextAlign.center)),
    ...rows.map((m)=>Card(child:ListTile(
     leading:const CircleAvatar(backgroundColor:Color(0xFFFFE3DB),child:Icon(Icons.restaurant,color:coral)),
     title:Text(m['name']?.toString()??'Meal',style:const TextStyle(fontWeight:FontWeight.w800)),
     subtitle:Text('${m['branchName']??'Branch'} • TSh ${m['priceTzs']??0}\n${m['isAvailable']==true?'Available':'Unavailable'}'),
     isThreeLine:true,onTap:()=>editMeal(m),
     trailing:Switch(value:m['isAvailable']==true,onChanged:busy?null:(v)=>toggle(m,v),activeColor:coral),
    ))),
   ]));
  }),
 );
}
