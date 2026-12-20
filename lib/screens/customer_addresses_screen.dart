import 'package:flutter/material.dart';
import '../models/customer_account.dart';
import '../services/customer_account_api.dart';

class CustomerAddressesScreen extends StatefulWidget{
 const CustomerAddressesScreen({super.key,required this.api});final CustomerAccountApi api;
 @override State<CustomerAddressesScreen> createState()=>_CustomerAddressesScreenState();
}
class _CustomerAddressesScreenState extends State<CustomerAddressesScreen>{
 bool loading=true;String? error;List<CustomerAddress> addresses=[];
 @override void initState(){super.initState();load();}
 Future<void> load()async{setState(()=>loading=true);try{final rows=await widget.api.fetchAddresses();if(mounted)setState(()=>addresses=rows);}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>loading=false);}}
 Future<void> addAddress()async{
  final label=TextEditingController(),name=TextEditingController(),phone=TextEditingController(),address=TextEditingController(),landmark=TextEditingController();
  final form=await showDialog<Map<String,String>>(context:context,builder:(context)=>AlertDialog(
   title:const Text('Add delivery address'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
    TextField(controller:label,decoration:const InputDecoration(labelText:'Label (Home / Work)')),
    TextField(controller:name,decoration:const InputDecoration(labelText:'Recipient name')),
    TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Phone number')),
    TextField(controller:address,decoration:const InputDecoration(labelText:'Street, ward, district')),
    TextField(controller:landmark,decoration:const InputDecoration(labelText:'Landmark (optional)')),
   ])),
   actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(context,{'label':label.text.trim(),'recipientName':name.text.trim(),'recipientPhone':phone.text.trim(),'addressText':address.text.trim(),'landmark':landmark.text.trim()}),child:const Text('Save'))]));
  label.dispose();name.dispose();phone.dispose();address.dispose();landmark.dispose();
  if(form==null)return;
  if(['label','recipientName','recipientPhone','addressText'].any((k)=>(form[k]??'').isEmpty)){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Fill all required address fields.')));return;}
  try{await widget.api.createAddress(form);await load();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
 }
 Future<void> setDefault(CustomerAddress a)async{try{await widget.api.setDefaultAddress(a.id);await load();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}
 Future<void> remove(CustomerAddress a)async{try{await widget.api.deleteAddress(a.id);await load();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Delivery addresses'),actions:[IconButton(onPressed:loading?null:load,icon:const Icon(Icons.refresh))]),
  floatingActionButton:FloatingActionButton.extended(onPressed:addAddress,icon:const Icon(Icons.add),label:const Text('Add address')),
  body:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text(error!),FilledButton(onPressed:load,child:const Text('Retry'))])):
  addresses.isEmpty?const Center(child:Text('No saved addresses yet. Add your first address.')):ListView(padding:const EdgeInsets.all(16),children:addresses.map((a)=>Card(child:ListTile(
   leading:Icon(a.isDefault?Icons.home:Icons.location_on_outlined,color:a.isDefault?Theme.of(context).colorScheme.primary:null),
   title:Text(a.label,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${a.recipientName} • ${a.recipientPhone}\n${a.addressText}'),
   isThreeLine:true,trailing:PopupMenuButton<String>(onSelected:(v)=>v=='default'?setDefault(a):remove(a),itemBuilder:(_)=>[
    if(!a.isDefault)const PopupMenuItem(value:'default',child:Text('Set as default')),
    const PopupMenuItem(value:'delete',child:Text('Delete')),
   ]),
  ))).toList()),
 );
}
