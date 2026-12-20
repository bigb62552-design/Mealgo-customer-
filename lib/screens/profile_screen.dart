import 'package:flutter/material.dart';
import '../services/customer_account_api.dart';
import '../services/customer_orders_api.dart';
import '../state/cart_store.dart';
import '../widgets/mealgo_logo.dart';
import 'customer_orders_screen.dart';
import 'customer_addresses_screen.dart';
import 'feature_screens.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key,required this.cartStore,required this.accessToken,required this.onSignOut});
  final CartStore cartStore;final String accessToken;final VoidCallback onSignOut;
  @override State<ProfileScreen> createState()=>_ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen>{
 late final accountApi=CustomerAccountApi(accessToken:widget.accessToken);
 late final ordersApi=CustomerOrdersApi(accessToken:widget.accessToken);
 late Future<dynamic> profile=accountApi.fetchProfile();
 @override void dispose(){accountApi.close();ordersApi.close();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[
  const Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[MealGoLogo(compact:true),Text('My profile',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900))]),
  const SizedBox(height:22),
  FutureBuilder(future:profile,builder:(context,s){
   if(s.connectionState==ConnectionState.waiting)return const Center(child:Padding(padding:EdgeInsets.all(16),child:CircularProgressIndicator()));
   if(s.hasError)return ListTile(leading:const Icon(Icons.person_outline),title:const Text('Customer account'),subtitle:const Text('Profile details unavailable'),trailing:IconButton(onPressed:()=>setState(()=>profile=accountApi.fetchProfile()),icon:const Icon(Icons.refresh)));
   final p=s.data;
   return Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(p.fullName,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(p.phoneE164),));
  }),
  const SizedBox(height:12),
  ListTile(leading:const Icon(Icons.receipt_long_outlined),title:const Text('My orders'),subtitle:const Text('Current and previous orders'),trailing:const Icon(Icons.chevron_right),
   onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>CustomerOrdersScreen(api:ordersApi)))),
  ListTile(leading:const Icon(Icons.location_on_outlined),title:const Text('Delivery addresses'),subtitle:const Text('Manage home, work and other locations'),trailing:const Icon(Icons.chevron_right),
   onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>CustomerAddressesScreen(api:accountApi)))),
  const Divider(height:28),
  const Text('MORE MEALGO FEATURES',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:.5)),
  ...mealGoCustomerScreens.where((info)=>!['My orders','Address book','Add address'].contains(info.title)).map((info)=>ListTile(
   contentPadding:EdgeInsets.zero,leading:Icon(info.icon,color:const Color(0xFFFF6B4A)),title:Text(info.title),trailing:const Icon(Icons.chevron_right),
   onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>MealGoFeatureScreen(info:info,cartStore:widget.cartStore))))),
  const SizedBox(height:12),
  OutlinedButton.icon(onPressed:widget.onSignOut,icon:const Icon(Icons.logout),label:const Text('Sign out')),
 ]);
}
