import 'package:flutter/material.dart';
import '../services/admin_api.dart';
import 'admin_auth_gate.dart';
class AdminShell extends StatefulWidget{const AdminShell({super.key});@override State<AdminShell> createState()=>_AdminShellState();}
class _AdminShellState extends State<AdminShell>{int index=0;static const titles=['Overview','Orders','Approvals','Packaging','Finance','Audit log','Settings'];final icons=[Icons.dashboard_outlined,Icons.receipt_long,Icons.verified_user_outlined,Icons.inventory_2_outlined,Icons.payments_outlined,Icons.history,Icons.settings_outlined];
@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text('MealGo Admin · ${titles[index]}'),actions:[IconButton(tooltip:'Sign out',onPressed:()async{await AdminApi.instance.signOut();if(mounted)Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder:(_)=>const AdminAuthGate()),(_)=>false);},icon:const Icon(Icons.logout))]),body:IndexedStack(index:index,children:const [_Overview(),_Orders(),_Approvals(),_PackagingOps(),_Finance(),_AuditLogs(),_Settings()]),bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(v)=>setState(()=>index=v),destinations:List.generate(titles.length,(i)=>NavigationDestination(icon:Icon(icons[i]),label:titles[i]))));}
class _Overview extends StatefulWidget{const _Overview();@override State<_Overview> createState()=>_OverviewState();}
class _OverviewState extends State<_Overview>{late Future<Map<String,dynamic>> future;@override void initState(){super.initState();future=AdminApi.instance.get('/admin/me/overview');}
@override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,s){if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());if(s.hasError)return _Error(s.error.toString(),()=>setState(()=>future=AdminApi.instance.get('/admin/me/overview')));final d=(s.data?['data'] as Map<String,dynamic>?)??{};return RefreshIndicator(onRefresh:()async=>setState(()=>future=AdminApi.instance.get('/admin/me/overview')),child:ListView(padding:const EdgeInsets.all(18),children:[const Text('Live platform overview',style:TextStyle(fontSize:25,fontWeight:FontWeight.bold)),const SizedBox(height:16),Wrap(spacing:10,runSpacing:10,children:[_Metric('Customers','${d['customers']??0}'),_Metric('Merchants','${d['merchants']??0}'),_Metric('Riders','${d['riders']??0}'),_Metric('Active orders','${d['activeOrders']??0}'),_Metric('Orders last 24h','${d['ordersLast24Hours']??0}'),_Metric('Delivered today','TSh ${d['deliveredValueToday']??0}')]) ]));});}
class _Metric extends StatelessWidget{const _Metric(this.label,this.value);final String label,value;@override Widget build(BuildContext context)=>SizedBox(width:MediaQuery.sizeOf(context).width/2-24,child:Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label),const SizedBox(height:8),Text(value,style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold))]))));}
class _Orders extends StatefulWidget{const _Orders();@override State<_Orders> createState()=>_OrdersState();}
class _OrdersState extends State<_Orders>{late Future<Map<String,dynamic>> future;@override void initState(){super.initState();future=AdminApi.instance.get('/admin/me/orders');}
@override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,s){if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());if(s.hasError)return _Error(s.error.toString(),()=>setState(()=>future=AdminApi.instance.get('/admin/me/orders')));final rows=((s.data?['data'] as List?)??[]).cast<Map<String,dynamic>>();return RefreshIndicator(onRefresh:()async=>setState(()=>future=AdminApi.instance.get('/admin/me/orders')),child:ListView(padding:const EdgeInsets.all(16),children:[const Text('Live platform orders',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),...rows.map((o)=>Card(child:ListTile(title:Text(o['orderNumber']?.toString()??o['id']?.toString()??'Order'),subtitle:Text('${o['customerName']??'Customer'} • ${o['merchantName']??'Merchant'} • ${o['status']??''}'),trailing:Text('TSh ${o['totalTzs']??0}'))))]));});}
class _Approvals extends StatefulWidget{const _Approvals();@override State<_Approvals> createState()=>_ApprovalsState();}
class _ApprovalsState extends State<_Approvals>{
 late Future<Map<String,dynamic>> future;
 @override void initState(){super.initState();future=AdminApi.instance.get('/admin/me/verifications/pending');}
 Future<void> reload()async{setState(()=>future=AdminApi.instance.get('/admin/me/verifications/pending'));}
 Future<void> decide(String type,String id,String status)async{
  try{await AdminApi.instance.patch('/admin/me/${type}s/$id/verification',{'status':status});if(mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${type[0].toUpperCase()+type.substring(1)} $status')));await reload();}}
  catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
 }
 Widget item(Map<String,dynamic> row,String type){
  final id=row['id']?.toString()??'';
  final name=(row['displayName']??row['fullName']??'Unnamed').toString();
  return Card(child:ListTile(title:Text(name),subtitle:Text('${row['phone']??'No phone'} • ${type=='rider'?(row['transportType']??'Rider'):'Merchant'}'),isThreeLine:true,trailing:Wrap(children:[IconButton(tooltip:'Reject',onPressed:()=>decide(type,id,'rejected'),icon:const Icon(Icons.close,color:Colors.red)),IconButton(tooltip:'Approve',onPressed:()=>decide(type,id,'approved'),icon:const Icon(Icons.check_circle,color:Colors.green))])));
 }
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,s){
  if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
  if(s.hasError)return _Error(s.error.toString(),reload);
  final d=(s.data?['data'] as Map<String,dynamic>?)??{};
  final merchants=((d['merchants'] as List?)??[]).cast<Map<String,dynamic>>();
  final riders=((d['riders'] as List?)??[]).cast<Map<String,dynamic>>();
  return RefreshIndicator(onRefresh:reload,child:ListView(padding:const EdgeInsets.all(16),children:[
   const Text('Pending merchant applications',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
   if(merchants.isEmpty)const ListTile(title:Text('No pending merchants')),
   ...merchants.map((r)=>item(r,'merchant')),
   const SizedBox(height:18),
   const Text('Pending rider applications',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
   if(riders.isEmpty)const ListTile(title:Text('No pending riders')),
   ...riders.map((r)=>item(r,'rider')),
  ]));
 });
}

class _PackagingOps extends StatefulWidget{const _PackagingOps();@override State<_PackagingOps> createState()=>_PackagingOpsState();}
class _PackagingOpsState extends State<_PackagingOps>{
 late Future<Map<String,dynamic>> future;
 @override void initState(){super.initState();future=AdminApi.instance.get('/admin/me/packaging-requests');}
 Future<void> reload()async{setState(()=>future=AdminApi.instance.get('/admin/me/packaging-requests'));}
 Future<void> update(String id,String status)async{
  try{await AdminApi.instance.patch('/admin/me/packaging-requests/$id',{'status':status});if(mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Packaging request $status')));await reload();}}
  catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
 }
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,s){
  if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
  if(s.hasError)return _Error(s.error.toString(),reload);
  final rows=((s.data?['data'] as List?)??[]).cast<Map<String,dynamic>>();
  return RefreshIndicator(onRefresh:reload,child:ListView(padding:const EdgeInsets.all(16),children:[
   const Text('MealGo packaging operations',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
   if(rows.isEmpty)const ListTile(title:Text('No packaging requests')),
   ...rows.map((r){final id=r['id']?.toString()??'';final status=r['status']?.toString()??'submitted';
    return Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text(r['merchantName']?.toString()??'Merchant',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
     Text('${r['branchName']??'All branches'} • $status'),
     Text('Bags: ${r['paperBagsQty']??0} • Boxes: ${r['mealBoxesQty']??0} • Cups: ${r['drinkCupsQty']??0}'),
     if((r['merchantNote']??'').toString().isNotEmpty)Text('Note: ${r['merchantNote']}'),
     Wrap(spacing:8,children:[
      if(status=='submitted')OutlinedButton(onPressed:()=>update(id,'reviewing'),child:const Text('Review')),
      if(status=='submitted'||status=='reviewing')...[
       FilledButton(onPressed:()=>update(id,'approved'),child:const Text('Approve')),
       TextButton(onPressed:()=>update(id,'rejected'),child:const Text('Reject')),
      ],
      if(status=='approved')FilledButton(onPressed:()=>update(id,'fulfilled'),child:const Text('Mark fulfilled')),
     ]),
    ])));
   }),
  ]));
 });
}
class _Finance extends StatefulWidget{const _Finance();@override State<_Finance> createState()=>_FinanceState();}
class _FinanceState extends State<_Finance>{
 late Future<Map<String,dynamic>> future;
 @override void initState(){super.initState();future=AdminApi.instance.get('/admin/me/finance/summary');}
 Future<void> reload()async{setState(()=>future=AdminApi.instance.get('/admin/me/finance/summary'));}
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,s){
  if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
  if(s.hasError)return _Error(s.error.toString(),reload);
  final d=(s.data?['data'] as Map<String,dynamic>?)??{};
  return RefreshIndicator(onRefresh:reload,child:ListView(padding:const EdgeInsets.all(18),children:[
   const Text('Finance visibility',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
   const SizedBox(height:8),
   const Text('Hizi ni takwimu za oda zilizowasilishwa (GMV), si mapato ya MealGo wala fedha zilizolipwa.'),
   const SizedBox(height:14),
   Wrap(spacing:10,runSpacing:10,children:[
    _Metric('Delivered orders','${d['deliveredOrders']??0}'),
    _Metric('Open orders','${d['openOrders']??0}'),
    _Metric('Gross delivered value','TSh ${d['grossDeliveredTzs']??0}'),
    _Metric('Delivery fees in delivered orders','TSh ${d['deliveredFeesTzs']??0}'),
    _Metric('Delivered today','${d['deliveredToday']??0}'),
    _Metric('Gross delivered today','TSh ${d['grossDeliveredTodayTzs']??0}'),
   ]),
   const SizedBox(height:18),
   const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('Payment collection, merchant settlements, rider payouts, platform commission and refunds remain disabled until a payment provider and double-entry ledger are connected.'))),
  ]));
 });
}
class _AuditLogs extends StatefulWidget{const _AuditLogs();@override State<_AuditLogs> createState()=>_AuditLogsState();}
class _AuditLogsState extends State<_AuditLogs>{
 late Future<Map<String,dynamic>> future;
 @override void initState(){super.initState();future=AdminApi.instance.get('/admin/me/audit-logs');}
 Future<void> reload()async{setState(()=>future=AdminApi.instance.get('/admin/me/audit-logs'));}
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,s){
  if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
  if(s.hasError)return _Error(s.error.toString(),reload);
  final rows=((s.data?['data'] as List?)??[]).cast<Map<String,dynamic>>();
  return RefreshIndicator(onRefresh:reload,child:ListView(padding:const EdgeInsets.all(16),children:[
   const Text('Admin audit history',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
   const Text('Administrative approvals and packaging decisions are recorded with actor, target and time.'),
   if(rows.isEmpty)const ListTile(title:Text('No audit events recorded yet.')),
   ...rows.map((r)=>Card(child:ListTile(
    leading:const Icon(Icons.history),
    title:Text(r['action']?.toString()??'Admin action',style:const TextStyle(fontWeight:FontWeight.bold)),
    subtitle:Text('${r['entityType']??''} • ${r['entityId']??''}\\nBy: ${r['actorName']??r['actorPhone']??'Admin'}\\n${r['createdAt']??''}'),
    isThreeLine:true,
   ))),
  ]));
 });
}
class _Settings extends StatelessWidget{const _Settings();@override Widget build(BuildContext context)=>const _Info(title:'Administration settings',detail:'Admin session is authenticated. Role management, audit-log browsing and operational configuration endpoints are still to be implemented.');}
class _Info extends StatelessWidget{const _Info({required this.title,required this.detail});final String title,detail;@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[Text(title,style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),const SizedBox(height:12),Card(child:Padding(padding:const EdgeInsets.all(18),child:Text(detail))) ]);}
class _Error extends StatelessWidget{const _Error(this.message,this.retry);final String message;final VoidCallback retry;@override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(message,textAlign:TextAlign.center),const SizedBox(height:12),FilledButton(onPressed:retry,child:const Text('Retry'))])));}
