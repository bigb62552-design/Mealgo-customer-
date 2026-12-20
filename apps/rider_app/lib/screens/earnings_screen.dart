import 'package:flutter/material.dart';
import '../services/rider_api.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});
  @override State<EarningsScreen> createState()=>_EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  bool loading=true;
  String? error;
  List<Map<String,dynamic>> completed=[];
  @override void initState(){super.initState();load();}
  Future<void> load()async{
    setState(()=>loading=true);
    try{
      final result=await RiderApi.instance.get('/rider/me/history');
      if(mounted)setState(()=>completed=((result['data'] as List?)??[]).cast<Map<String,dynamic>>());
    }catch(e){if(mounted)setState(()=>error=e.toString().replaceFirst('Exception: ',''));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Delivery history'),actions:[IconButton(onPressed:loading?null:load,icon:const Icon(Icons.refresh))]),
    body:RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(18),children:[
      const Text('Completed deliveries',style:TextStyle(fontSize:25,fontWeight:FontWeight.w900)),
      const SizedBox(height:8),
      const Text('Hapa unaona oda ulizokamilisha. Malipo na payout bado hayajaunganishwa, hivyo hatuonyeshi mapato ya kubuni.'),
      const SizedBox(height:14),
      if(loading)const Center(child:Padding(padding:EdgeInsets.all(24),child:CircularProgressIndicator())),
      if(error!=null)Card(child:ListTile(title:Text(error!),trailing:TextButton(onPressed:load,child:const Text('Retry')))),
      if(!loading&&error==null)Card(child:ListTile(
        leading:const Icon(Icons.delivery_dining),
        title:const Text('Total completed'),
        trailing:Text('${completed.length}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
      )),
      if(!loading&&error==null&&completed.isEmpty)const Padding(padding:EdgeInsets.all(20),child:Text('Bado hujakamilisha delivery.')),
      ...completed.map((o)=>Card(child:ListTile(
        leading:const Icon(Icons.check_circle_outline),
        title:Text(o['orderNumber']?.toString()??'Order'),
        subtitle:Text('${o['merchantName']??'Merchant'} • ${o['completedAt']??''}'),
        trailing:const Text('Delivered'),
      ))),
    ])),
  );
}
