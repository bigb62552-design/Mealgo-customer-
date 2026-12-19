import 'package:flutter/material.dart';
import 'feature_screens.dart';
import '../state/cart_store.dart';
import '../widgets/mealgo_logo.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.cartStore});
  final CartStore cartStore;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [MealGoLogo(compact: true), Text('My profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900))]),
    const SizedBox(height: 24),
    const CircleAvatar(radius: 38, backgroundColor: Color(0xFFFFE3DB), child: Icon(Icons.person, size: 42, color: Color(0xFF24201F))),
    const SizedBox(height: 10),
    const Center(child: Text('Welcome to MealGo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    const Center(child: Text('Sign in to manage your orders', style: TextStyle(color: Colors.black54))),
    const SizedBox(height: 20),
    const Text('ALL 30 CUSTOMER SCREENS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .5)),
    const SizedBox(height: 8),
    ...mealGoCustomerScreens.map((info) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(info.icon, color: const Color(0xFFFF6B4A)),
      title: Text(info.title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MealGoFeatureScreen(info: info, cartStore: cartStore))),
    )),
  ]);
}
