import 'package:flutter/material.dart';
import '../data/demo_tasks.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('MEALGO RIDER', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.4)),
        const SizedBox(height: 18),
        const Text('Habari, Rider 👋', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const Text('Uko tayari kupokea oda mpya?'),
        const SizedBox(height: 20),
        Card(child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Hali ya kazi', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            const Text('Offline', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
            const Text('Hii ni demo. Hakuna oda halisi inayotumwa.'),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Online mode itahitaji akaunti na API.'))), icon: const Icon(Icons.power_settings_new), label: const Text('Go online')),
          ]),
        )),
        const SizedBox(height: 18),
        const Text('Muhtasari wa leo', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(children: const [
          Expanded(child: _Metric(label: 'Deliveries', value: '0', icon: Icons.local_shipping_outlined)),
          SizedBox(width: 10),
          Expanded(child: _Metric(label: 'Earnings', value: 'TSh 0', icon: Icons.payments_outlined)),
        ]),
        const SizedBox(height: 22),
        const Text('Oda zinazopatikana (demo)', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        ...demoTasks.take(2).map((task) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(child: Icon(Icons.restaurant)),
          title: Text(task.restaurant),
          subtitle: Text('${task.address} • ${task.distanceKm} km'),
          trailing: Text('TSh ${task.feeTzs}'),
        )),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      Text(label),
    ]),
  ));
}
