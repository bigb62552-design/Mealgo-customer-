import 'package:flutter/material.dart';
import '../services/merchant_api.dart';
import 'merchant_auth_gate.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late Future<List<Map<String,dynamic>>> _orders;
  late Future<List<Map<String,dynamic>>> _meals;
  late final TabController _tabs;
  static const ink = Color(0xFF24201F);
  static const coral = Color(0xFFFF6B4A);
  @override void initState() { super.initState(); _tabs = TabController(length:2,vsync:this); _reload(); }
  void _reload() { _orders = MerchantApi.instance.orders(); _meals = MerchantApi.instance.meals(); }
  @override void dispose() { _tabs.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MealGo Merchant',style:TextStyle(fontWeight:FontWeight.w900)),actions:[
      IconButton(onPressed:() async { await MerchantApi.instance.signOut(); if(mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder:(_)=>const MerchantAuthGate()),(_)=>false); },icon:const Icon(Icons.logout))
    ],bottom:TabBar(controller:_tabs,labelColor:coral,unselectedLabelColor:Colors.black54,indicatorColor:coral,tabs:const [Tab(text:'Orders',icon:Icon(Icons.receipt_long)),Tab(text:'Menu',icon:Icon(Icons.restaurant_menu))])),
    body:TabBarView(controller:_tabs,children:[_ordersView(),_menuView()]),
  );

  Widget _ordersView() => FutureBuilder<List<Map<String,dynamic>>>(future:_orders,builder:(context,s){
    if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
    if(s.hasError)return _error(s.error,()=>setState(()=>_orders=MerchantApi.instance.orders()));
    final rows=s.data??[]; final active=rows.where((o)=>!['delivered','rejected','cancelled'].contains(o['status'])).length;
    return RefreshIndicator(onRefresh:()async{setState(()=>_orders=MerchantApi.instance.orders());await _orders;},child:ListView(padding:const EdgeInsets.all(16),children:[
      _hero('LIVE MERCHANT OPERATIONS','Keep your kitchen moving.','Orders from your merchant account.'),
      const SizedBox(height:14),Row(children:[Expanded(child:_metric('Orders loaded','${rows.length}',Icons.receipt_long)),const SizedBox(width:10),Expanded(child:_metric('Active orders','$active',Icons.notifications_active_outlined))]),
      const SizedBox(height:18),Text('Recent orders',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
      ...rows.take(30).map((o)=>Card(child:ListTile(title:Text(o['orderNumber']?.toString()??'Order',style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text('${o['branchName']??'Branch'} • ${o['status']??''}'),trailing:Text('TSh ${o['totalTzs']??0}'))))
    ]));
  });

  Widget _menuView() => FutureBuilder<List<Map<String,dynamic>>>(future:_meals,builder:(context,s){
    if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
    if(s.hasError)return _error(s.error,()=>setState(()=>_meals=MerchantApi.instance.meals()));
    final rows=s.data??[];
    return RefreshIndicator(onRefresh:()async{setState(()=>_meals=MerchantApi.instance.meals());await _meals;},child:ListView(padding:const EdgeInsets.all(16),children:[
      _hero('YOUR FOOD CATALOG','Manage your menu.','Update prices and availability for your meals.'),
      const SizedBox(height:14),Row(children:[Expanded(child:_metric('Menu items','${rows.length}',Icons.fastfood)),const SizedBox(width:10),Expanded(child:_metric('Available','${rows.where((m)=>m['isAvailable']==true).length}',Icons.check_circle_outline))]),
      const SizedBox(height:16),FilledButton.icon(onPressed:_createMeal,icon:const Icon(Icons.add),label:const Text('Add menu item')),const SizedBox(height:8),...rows.map((m)=>Card(child:ListTile(leading:CircleAvatar(backgroundColor:coral.withOpacity(.12),child:const Icon(Icons.restaurant,color:coral)),title:Text(m['name']?.toString()??'Meal',style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text('${m['branchName']??'Branch'} • TSh ${m['priceTzs']??0}'),onTap:()=>_editMeal(m),trailing:Switch(value:m['isAvailable']==true,activeColor:coral,onChanged:(v)async{try{await MerchantApi.instance.setMealAvailability(m['id'].toString(),v);if(mounted)setState(()=>_meals=MerchantApi.instance.meals());}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}})))),
      if(rows.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('Your menu is empty. Menu items will appear here once they are added to your branch.',textAlign:TextAlign.center))
    ]));
  });

  Future<void> _createMeal() async {
    final branches=await MerchantApi.instance.branches();
    if(!mounted)return;
    if(branches.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('No merchant branch is available for this account yet.')));return;}
    final name=TextEditingController(), price=TextEditingController(), description=TextEditingController();
    String branchId=branches.first['id'].toString();
    final saved=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
      title:const Text('Add menu item'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButtonFormField<String>(value:branchId,decoration:const InputDecoration(labelText:'Branch'),items:branches.map((b)=>DropdownMenuItem<String>(value:b['id'].toString(),child:Text(b['name'].toString()))).toList(),onChanged:(v){if(v!=null)setDialog(()=>branchId=v);}),
        TextField(controller:name,decoration:const InputDecoration(labelText:'Meal name')),
        TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Price (TZS)')),
        TextField(controller:description,maxLines:3,decoration:const InputDecoration(labelText:'Description')),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Create'))],
    )));
    if(saved!=true)return;
    try {
      await MerchantApi.instance.createMeal(branchId:branchId,name:name.text.trim(),priceTzs:int.parse(price.text.trim()),description:description.text.trim());
      if(mounted)setState(()=>_meals=MerchantApi.instance.meals());
    } catch(e) { if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString()))); }
  }

  Future<void> _editMeal(Map<String,dynamic> meal) async {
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
    if(saved!=true)return;
    try {
      await MerchantApi.instance.updateMeal(meal['id'].toString(),name:name.text.trim(),priceTzs:int.parse(price.text.trim()),description:description.text.trim());
      if(mounted)setState(()=>_meals=MerchantApi.instance.meals());
    } catch(e) { if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString()))); }
  }

  Widget _hero(String eyebrow,String heading,String sub)=>Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:ink,borderRadius:BorderRadius.circular(22)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(eyebrow,style:const TextStyle(color:Colors.white70,fontSize:11,letterSpacing:1.1)),const SizedBox(height:10),Text(heading,style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text(sub,style:const TextStyle(color:Colors.white70))]));
  Widget _metric(String label,String value,IconData icon)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:coral),const SizedBox(height:12),Text(value,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(color:Colors.black54))])));
  Widget _error(Object? error,VoidCallback retry)=>Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(error.toString()),FilledButton(onPressed:retry,child:const Text('Retry'))])));
}
