import 'package:flutter/material.dart';
import '../services/customer_orders_api.dart';
import '../state/cart_store.dart';
class CheckoutScreen extends StatefulWidget{
 const CheckoutScreen({super.key,required this.cartStore,required this.accessToken});final CartStore cartStore;final String accessToken;
 @override State<CheckoutScreen> createState()=>_CheckoutScreenState();
}
class _CheckoutScreenState extends State<CheckoutScreen>{
 final name=TextEditingController(),phone=TextEditingController(),address=TextEditingController(),landmark=TextEditingController(),note=TextEditingController();
 bool submitting=false;late final api=CustomerOrdersApi(accessToken:widget.accessToken);
 @override void dispose(){name.dispose();phone.dispose();address.dispose();landmark.dispose();note.dispose();api.close();super.dispose();}
 Future<void> placeOrder()async{
  if(name.text.trim().isEmpty||phone.text.trim().isEmpty||address.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Jaza jina, simu na anwani ya delivery.')));return;}
  final cart=widget.cartStore;if(cart.meals.isEmpty||cart.hasDemoMeals||cart.branchIds.length!=1)return;
  setState(()=>submitting=true);
  try{
   final response=await api.createOrder(branchId:cart.branchIds.single,items:cart.meals.map((m)=>{'mealId':m.id,'quantity':cart.quantity(m)}).toList(),
    deliveryAddress:{'recipientName':name.text.trim(),'recipientPhone':phone.text.trim(),'addressText':address.text.trim(),'landmark':landmark.text.trim()},customerNote:note.text);
   final data=response['data'] as Map<String,dynamic>;final order=data['order'] as Map<String,dynamic>;final deliveryPin=data['deliveryPin']?.toString()??'Unavailable';cart.clear();if(!mounted)return;
   await showDialog<void>(context:context,builder:(context)=>AlertDialog(title:const Text('Order received'),content:Text('Order ${order['orderNumber']} imepokelewa. Hali: ${order['status']}.\\n\\nPIN ya kumkabidhi rider: ${deliveryPin}\\nUsimpe mtu PIN hii mpaka chakula kifike.'),actions:[TextButton(onPressed:()=>Navigator.of(context).pop(),child:const Text('Done'))]));
   if(mounted)Navigator.of(context).popUntil((route)=>route.isFirst);
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  finally{if(mounted)setState(()=>submitting=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Checkout')),body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('Delivery details',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const SizedBox(height:14),
  TextField(controller:name,decoration:const InputDecoration(labelText:'Recipient full name')),
  TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Phone number')),
  TextField(controller:address,maxLines:2,decoration:const InputDecoration(labelText:'Delivery address (street, ward, district)')),
  TextField(controller:landmark,decoration:const InputDecoration(labelText:'Landmark (optional)')),
  TextField(controller:note,maxLines:2,decoration:const InputDecoration(labelText:'Note to restaurant (optional)')),
  const SizedBox(height:18),const Text('Payment method',style:TextStyle(fontWeight:FontWeight.bold)),
  const ListTile(leading:Icon(Icons.payments_outlined),title:Text('Cash on delivery'),subtitle:Text('Mobile money payments will be enabled after provider and settlement setup.')),
  const Divider(),
  ...widget.cartStore.meals.map((m)=>ListTile(title:Text(m.name),subtitle:Text('Qty ${widget.cartStore.quantity(m)}'),trailing:Text('TSh ${m.price*widget.cartStore.quantity(m)}'))),
  ListTile(title:const Text('Subtotal (server confirms final price)'),trailing:Text('TSh ${widget.cartStore.total}',style:const TextStyle(fontWeight:FontWeight.w900))),
  const SizedBox(height:12),FilledButton(onPressed:submitting?null:placeOrder,child:Text(submitting?'Placing order…':'Place order')),
 ]));
}
