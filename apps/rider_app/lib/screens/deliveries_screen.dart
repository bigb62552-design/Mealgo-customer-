import 'package:flutter/material.dart';
import '../services/rider_api.dart';
class DeliveriesScreen extends StatefulWidget {const DeliveriesScreen({super.key});@override State<DeliveriesScreen> createState()=>_DeliveriesScreenState();}
class _DeliveriesScreenState extends State<DeliveriesScreen>{
 bool loading=true;String? error;List<Map<String,dynamic>> available=[],mine=[];
 @override void initState(){super.initState();load();}
 Future<void> load()async{setState(()=>loading=true);try{final a=await RiderApi.instance.get('/rider/me/orders/available');final m=await RiderApi.instance.get('/rider/me/orders');if(mounted)setState((){available=((a['data'] as List?)??[]).cast<Map<String,dynamic>>();mine=((m['data'] as List?)??[]).cast<Map<String,dynamic>>();error=null;});}catch(e){if(mounted)setState(()=>error=e.toString().replaceFirst('Exception: ',''));}finally{if(mounted)setState(()=>loading=false);}}
 Future<void> action(String id,String path)async{
 String? pin;
 if(path=='deliver'){
  final controller=TextEditingController();
  pin=await showDialog<String>(context:context,builder:(context)=>AlertDialog(
   title:const Text('Confirm delivery'),
   content:TextField(controller:controller,keyboardType:TextInputType.number,maxLength:6,decoration:const InputDecoration(labelText:'Customer 6-digit delivery PIN')),
   actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(context,controller.text.trim()),child:const Text('Verify PIN'))]));
  controller.dispose();if(pin==null)return;
 }
 try{await RiderApi.instance.patch('/rider/me/orders/$id/$path',path=='deliver'?{'deliveryPin':pin}:null);await load();}
 catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Exception: ',''))));}
}
 Widget orderCard(Map<String,dynamic> o,{required bool assigned}){final id=o['id']?.toString()??'';final status=o['status']?.toString()??'';return Card(margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(o['orderNumber']?.toString()??id,style:const TextStyle(fontWeight:FontWeight.w900)),const SizedBox(height:6),Text(o['branchName']?.toString()??'Merchant'),Text('Pickup: ${o['pickupAddress']??'Not provided'}'),Text('Delivery: ${o['deliveryAddress']??'Not provided'}'),Text('Order total: TSh ${o['totalTzs']??0}'),const SizedBox(height:10),if(!assigned)SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>action(id,'claim'),child:const Text('Accept delivery'))),if(assigned&&status=='rider_assigned')SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>action(id,'pickup'),child:const Text('Confirm pickup'))),if(assigned&&status=='picked_up')SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>action(id,'deliver'),child:const Text('Confirm delivery')))])));}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Live deliveries'),actions:[IconButton(onPressed:loading?null:load,icon:const Icon(Icons.refresh))]),body:loading?const Center(child:CircularProgressIndicator()):RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(18),children:[if(error!=null)Card(child:Padding(padding:const EdgeInsets.all(14),child:Text(error!,style:const TextStyle(color:Colors.red)))),const Text('Assigned to me',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:10),if(mine.isEmpty)const Text('No active deliveries assigned.'),...mine.map((o)=>orderCard(o,assigned:true)),const SizedBox(height:18),const Text('Available orders',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:10),if(available.isEmpty)const Text('No orders available. Ensure your rider profile is approved and online.'),...available.map((o)=>orderCard(o,assigned:false))])));
}
