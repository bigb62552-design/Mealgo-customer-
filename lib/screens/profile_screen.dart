import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('My profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
    const SizedBox(height: 24),
    const CircleAvatar(radius: 38, backgroundColor: Color(0xFFFFE9A3), child: Icon(Icons.person, size: 42, color: Colors.black)),
    const SizedBox(height: 10),
    const Center(child: Text('Welcome to MealGo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    const Center(child: Text('Sign in to manage your orders', style: TextStyle(color: Colors.black54))),
    const SizedBox(height: 24),
    _ProfileItem(icon: Icons.receipt_long_outlined, title: 'My orders'),
    _ProfileItem(icon: Icons.location_on_outlined, title: 'Saved addresses'),
    _ProfileItem(icon: Icons.support_agent, title: 'Help & support'),
    _ProfileItem(icon: Icons.language, title: 'Language'),
    _ProfileItem(icon: Icons.info_outline, title: 'About MealGo'),
  ]);
}

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({required this.icon, required this.title});
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) => ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.chevron_right), onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title will be available in a later phase.'))));
}
