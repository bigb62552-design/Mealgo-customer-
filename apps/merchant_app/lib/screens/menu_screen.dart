import 'package:flutter/material.dart';
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Menu'),actions:[IconButton(onPressed:(){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Meal editor is not connected yet.')));},icon:const Icon(Icons.add))]),body:ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Manage meals, prices and availability.',style:TextStyle(color:Colors.black54)),
    ...[('Chicken burger','TSh 8,000',true),('Beef pizza medium','TSh 18,000',true),('Chicken biryani','TSh 11,000',false),('Passion juice','TSh 3,000',true)].map((m)=>Card(child:SwitchListTile(value:m.$3,onChanged:(_)=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Preview only.'))),title:Text(m.$1),subtitle:Text(m.$2),secondary:const Icon(Icons.restaurant,color:Color(0xFFFF6B4A))))),
    const Text('Sample menu only; changes are not saved to a server.',style:TextStyle(color:Colors.black54,fontSize:12)),
  ]));
}
