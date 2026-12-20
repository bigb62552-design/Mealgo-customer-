import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/rider_api.dart';
class DeliveriesScreen extends StatefulWidget {const DeliveriesScreen({super.key});@override State<DeliveriesScreen> createState()=>_DeliveriesScreenState();}
class _DeliveriesScreenState extends State<DeliveriesScreen>{
 bool loading=true;String? error,locationMessage;List<Map<String,dynamic>> available=[],mine=[];StreamSubscription<Position>? locationSubscription;
 @override void initState(){super.initState();load();}
 @override void dispose(){locationSubscription?.cancel();super.dispose();}
 Future<void> load()async{setState(()=>loading=true);try{final a=await RiderApi.instance.get('/rider/me/orders/available');final m=await RiderApi.instance.get('/rider/me/orders');if(mounted)setState((){available=((a['data'] as List?)??[]).cast<Map<String,dynamic>>();mine=((m['data'] as List?)??[]).cast<Map<String,dynamic>>();error=null;});await syncLocationSharing();}catch(e){if(mounted)setState(()=>error=e.toString().replaceFirst('Exception: ',''));}finally{if(mounted)setState(()=>loading=false);}}
 Future<void> syncLocationSharing()async{
  final active=mine.where((o)=>['rider_assigned','picked_up'].contains(o['status'])).toList();
  if(active.isEmpty){await locationSubscription?.cancel();locationSubscription=null;if(mounted)setState(()=>locationMessage='Location sharing is off. No active delivery.');return;}
  if(locationSubscription!=null)return;
  try{
   final serviceEnabled=await Geolocator.isLocationServiceEnabled();
   if(!serviceEnabled)throw Exception('Washa GPS ili mteja aone rider location.');
   var permission=await Geolocator.checkPermission();
   if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
   if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever)throw Exception('Ruhusa ya location imekataliwa. Washa location permission kwenye Settings.');
   if(!mounted)return;
   setState(()=>locationMessage='Sharing rider location while this screen is active.');
   locationSubscription=Geolocator.getPositionStream(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high,distanceFilter:20)).listen((position){
    for(final order in active){
     final id=order['id']?.toString();if(id==null)continue;
     RiderApi.instance.patch('/rider/me/location',{'orderId':id,'latitude':position.latitude,'longitude':position.longitude,'accuracyMeters':position.accuracy}).catchError((e){if(mounted)setState(()=>locationMessage='Location update failed: $e');return <String,dynamic>{};});
    }
   },onError:(Object e){if(mounted)setState(()=>locationMessage='GPS update error: $e');});
  }catch(e){if(mounted)setState(()=>locationMessage=e.toString().replaceFirst('Exception: ',''));}
 }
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
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Live deliveries'),actions:[IconButton(onPressed:loading?null:load,icon:const Icon(Icons.refresh))]),body:loading?const Center(child:CircularProgressIndicator()):RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(18),children:[if(error!=null)Card(child:Padding(padding:const EdgeInsets.all(14),child:Text(error!,style:const TextStyle(color:Colors.red)))),const Text('Assigned to me',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),if(locationMessage!=null)Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Text(locationMessage!,style:const TextStyle(fontSize:12,color:Colors.black54))),const SizedBox(height:10),if(mine.isEmpty)const Text('No active deliveries assigned.'),...mine.map((o)=>orderCard(o,assigned:true)),const SizedBox(height:18),const Text('Available orders',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:10),if(available.isEmpty)const Text('No orders available. Ensure your rider profile is approved and online.'),...available.map((o)=>orderCard(o,assigned:false))])));
}
