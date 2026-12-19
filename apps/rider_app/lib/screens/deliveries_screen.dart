import 'package:flutter/material.dart';
import '../data/demo_tasks.dart';
import '../models/delivery_task.dart';

class DeliveriesScreen extends StatefulWidget {
  const DeliveriesScreen({super.key});

  @override
  State<DeliveriesScreen> createState() => _DeliveriesScreenState();
}

class _DeliveriesScreenState extends State<DeliveriesScreen> {
  final Set<String> _accepted = {};

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Deliveries', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const Text('Oda za majaribio tu — hazitoki kwa wateja halisi.'),
        const SizedBox(height: 16),
        ...demoTasks.map((task) => _DeliveryCard(
          task: task,
          accepted: _accepted.contains(task.id),
          onAccept: () => setState(() => _accepted.add(task.id)),
        )),
      ],
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.task, required this.accepted, required this.onAccept});
  final DeliveryTask task;
  final bool accepted;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(task.id, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('TSh ${task.feeTzs}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 8),
        Text(task.restaurant, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text('Mteja: ${task.customer}'),
        Text('Eneo: ${task.address}'),
        Text('Umbali uliokadiriwa: ${task.distanceKm} km'),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: FilledButton(
          onPressed: accepted ? null : onAccept,
          child: Text(accepted ? 'Accepted (demo)' : 'Accept delivery'),
        )),
      ]),
    ),
  );
}
