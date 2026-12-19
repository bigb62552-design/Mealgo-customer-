import 'package:flutter/material.dart';
import '../services/merchant_api.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override State<OrdersScreen> createState()=>_OrdersScreenState();
}
class _OrdersScreenState extends State<OrdersScreen> {
  bool loading=true;
  String? error;
  List<Map<String,dynamic>> orders=[];
  @override void initState(){super.initState();load();}
  Future<void> load() async {
    setState(()=>loading=true);
    try { final result=await MerchantApi.instance.orders(); if(mounted)setState(()=>orders=result); }
    catch(e){if(mounted)setState(()=>error=e.toString().replaceFirst('Exception: ',''));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  String label(String s)=>switch(s){'pending_confirmation'=>'New','confirmed'=>'Confirmed','accepted'=>'Accepted','preparing'=>'Preparing','ready_for_pickup'=>'Ready for pickup','rejected'=>'Rejected','delivered'=>'Delivered',_=>s.replaceAll('_',' ')};
  Future<void> act(String id,String action) async {
    try { await MerchantApi.instance.updateOrder(id,action); await load(); }
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Exception: ',''))));}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Live orders',style:TextStyle(fontWeight:FontWeight.w900)),actions:[IconButton(onPressed:loading?null:load,icon:const Icon(Icons.refresh))]),
    body:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(error!,textAlign:TextAlign.center),const SizedBox(height:12),FilledButton(onPressed:load,child:const Text('Retry'))]))):orders.isEmpty?const Center(child:Text('Hakuna oda mpya kwa sasa.')):RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(16),children:[
      const Text('Oda kutoka MealGo API',style:TextStyle(color:Colors.black54)),
      ...orders.map((o){
        final status=o['status']?.toString()??'unknown';
        final id=o['id']?.toString()??'';
        final number=o['orderNumber']?.toString()??id;
        final total=o['totalTzs']?.toString()??'0';
        return Card(margin:const EdgeInsets.only(top:12),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Expanded(child:Text(number,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:17))),Chip(label:Text(label(status)))]),
          Text('${o['branchName']??'Branch'} • ${o['itemCount']??0} items',style:const TextStyle(color:Colors.black54)),
          if(o['deliveryAddress']!=null)Text('Delivery: ${o['deliveryAddress']}'),
          const SizedBox(height:6),Text('TSh $total',style:const TextStyle(fontWeight:FontWeight.w900)),
          Wrap(spacing:8,children:[
            if(status=='pending_confirmation')...[
              FilledButton(onPressed:()=>act(id,'accept'),child:const Text('Accept')),
              OutlinedButton(onPressed:()=>act(id,'reject'),child:const Text('Reject')),
            ],
            if(status=='confirmed')FilledButton(onPressed:()=>act(id,'accept'),child:const Text('Accept')),
            if(status=='accepted')FilledButton(onPressed:()=>act(id,'prepare'),child:const Text('Start preparing')),
            if(status=='preparing')FilledButton(onPressed:()=>act(id,'ready'),child:const Text('Mark ready')),
          ]),
        ])));
      }),
    ])),
  );
}
