import 'package:flutter/material.dart';
import '../data/demo_orders.dart';
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('MealGo Merchant',style:TextStyle(fontWeight:FontWeight.w900)),
      Text('Demo Restaurant • Morogoro',style:TextStyle(fontSize:12,color:Colors.black54)),
    ]),actions:[IconButton(onPressed:(){},icon:const Icon(Icons.notifications_none))]),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:const Color(0xFF24201F),borderRadius:BorderRadius.circular(22)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('TODAY AT A GLANCE',style:TextStyle(color:Colors.white70)),
        SizedBox(height:10),Text('Keep your kitchen moving.',style:TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900)),
        SizedBox(height:6),Text('Review incoming orders and keep your menu updated.',style:TextStyle(color:Colors.white70)),
      ])),
      const SizedBox(height:14),
      GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.5,children:[
        _metric('New orders','1',Icons.notifications_active_outlined),
        _metric('Orders today','12',Icons.receipt_long),
        _metric('Sales today','TSh 248k',Icons.payments_outlined),
        _metric('Menu items','24',Icons.restaurant_menu),
      ]),
      Text('Recent orders',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
      ...demoOrders.map((o)=>Card(child:ListTile(title:Text(o.id),subtitle:Text(o.customer),trailing:Text('TSh ${o.totalTzs}')))),
      const Text('Sample figures only. Live merchant data is not connected.',style:TextStyle(color:Colors.black54,fontSize:12)),
    ]),
  );
  Widget _metric(String label,String value,IconData icon)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(icon,color:const Color(0xFFFF6B4A)),const Spacer(),Text(value,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(color:Colors.black54)),
  ])));
}
