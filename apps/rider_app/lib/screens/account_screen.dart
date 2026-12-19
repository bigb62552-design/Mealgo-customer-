import 'package:flutter/material.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text('Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      const SizedBox(height: 18),
      const CircleAvatar(radius: 38, child: Icon(Icons.delivery_dining, size: 38)),
      const SizedBox(height: 10),
      const Center(child: Text('Rider Demo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20))),
      const Center(child: Text('Akaunti ya majaribio')),
      const SizedBox(height: 20),
      for (final item in const [
        (Icons.person_outline, 'Personal information'),
        (Icons.badge_outlined, 'Verification documents'),
        (Icons.directions_bike_outlined, 'Vehicle information'),
        (Icons.support_agent, 'Help and support'),
        (Icons.settings_outlined, 'Settings'),
      ])
        ListTile(
          leading: Icon(item.$1),
          title: Text(item.$2),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.$2} itaunganishwa kwenye hatua inayofuata.'))),
        ),
    ],
  );
}
