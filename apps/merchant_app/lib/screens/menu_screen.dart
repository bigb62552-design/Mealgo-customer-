import 'package:flutter/material.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final Map<String, bool> availability = {
    'Chicken burger': true,
    'Beef pizza medium': true,
    'Chicken biryani': false,
    'Passion juice': true,
  };
  final Map<String, String> prices = {
    'Chicken burger': 'TSh 8,000',
    'Beef pizza medium': 'TSh 18,000',
    'Chicken biryani': 'TSh 11,000',
    'Passion juice': 'TSh 3,000',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Menu'), actions: [
      IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add meal form will connect to the merchant API.'))), icon: const Icon(Icons.add)),
    ]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Manage meals, prices and availability.'),
      ...availability.keys.map((name) => Card(child: SwitchListTile(
        value: availability[name]!,
        onChanged: (value) => setState(() => availability[name] = value),
        title: Text(name),
        subtitle: Text('${prices[name]} · ${availability[name]! ? 'Available' : 'Unavailable'}'),
        secondary: const Icon(Icons.restaurant, color: Color(0xFFFF6B4A)),
      ))),
      const Text('Availability changes are local previews and are not saved to the server.', style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );
}
