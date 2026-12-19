import 'package:flutter/material.dart';
import 'packaging_request_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const CircleAvatar(radius: 32, backgroundColor: Color(0xFFFFE3DB), child: Icon(Icons.storefront, color: Color(0xFFFF6B4A), size: 32)),
      const SizedBox(height: 10),
      const Text('Demo Restaurant', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      const Text('Merchant account preview', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
      _item(context, Icons.store_outlined, 'Business profile', 'Name, contacts and branch details'),
      _item(context, Icons.schedule, 'Opening hours', 'Manage weekly availability'),
      Card(child: ListTile(
        leading: const Icon(Icons.inventory_2_outlined, color: Color(0xFFFF6B4A)),
        title: const Text('MealGo packaging'),
        subtitle: const Text('Request branded packaging'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PackagingRequestScreen())),
      )),
      _item(context, Icons.groups_outlined, 'Staff access', 'Manage authorized team members'),
      _item(context, Icons.account_balance_wallet_outlined, 'Payouts', 'Settlement history and statements'),
      _item(context, Icons.help_outline, 'Help and support', 'Get assistance from MealGo'),
      const Text('Merchant settings are previews until secure merchant services are connected.', style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );

  Widget _item(BuildContext context, IconData icon, String title, String subtitle) => Card(child: ListTile(
    leading: Icon(icon, color: const Color(0xFFFF6B4A)),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title: this module is not connected yet.'))),
  ));
}
