import 'package:flutter/material.dart';
import '../data/demo_orders.dart';
import '../models/merchant_order.dart';
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override State<OrdersScreen> createState()=>_OrdersScreenState();
}
class _OrdersScreenState extends State<OrdersScreen> {
  final orders=[...demoOrders];
  String label(MerchantOrderStatus s)=>switch(s){MerchantOrderStatus.newOrder=>'New',MerchantOrderStatus.accepted=>'Accepted',MerchantOrderStatus.preparing=>'Preparing',MerchantOrderStatus.ready=>'Ready for pickup',MerchantOrderStatus.completed=>'Completed',MerchantOrderStatus.rejected=>'Rejected'};
  void update(MerchantOrder order,MerchantOrderStatus status){setState((){final i=orders.indexWhere((o)=>o.id==order.id);if(i>=0)orders[i]=order.copyWith(status:status);});}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Orders',style:TextStyle(fontWeight:FontWeight.w900))),body:ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Manage incoming orders and preparation status.',style:TextStyle(color:Colors.black54)),
    ...orders.map((o)=>Card(margin:const EdgeInsets.only(top:12),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(o.id,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:17))),Chip(label:Text(label(o.status)))]),
      Text(o.customer,style:const TextStyle(color:Colors.black54)),
      ...o.items.map((item)=>Text('• $item')),
      const SizedBox(height:6),Text('TSh ${o.totalTzs}',style:const TextStyle(fontWeight:FontWeight.w900)),
      Wrap(spacing:8,children:[
        if(o.status==MerchantOrderStatus.newOrder)FilledButton(onPressed:()=>update(o,MerchantOrderStatus.accepted),child:const Text('Accept')),
        if(o.status==MerchantOrderStatus.newOrder)OutlinedButton(onPressed:()=>update(o,MerchantOrderStatus.rejected),child:const Text('Reject')),
        if(o.status==MerchantOrderStatus.accepted)FilledButton(onPressed:()=>update(o,MerchantOrderStatus.preparing),child:const Text('Start preparing')),
        if(o.status==MerchantOrderStatus.preparing)FilledButton(onPressed:()=>update(o,MerchantOrderStatus.ready),child:const Text('Mark ready')),
      ]),
    ])))),
    const Text('Status changes are local previews, not server updates.',style:TextStyle(color:Colors.black54,fontSize:12)),
  ]));
}
