import 'package:flutter/material.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;
  static const titles = ['Overview', 'Orders', 'Approvals', 'Finance', 'Settings'];

  @override
  Widget build(BuildContext context) {
    final icons = [Icons.dashboard_outlined, Icons.receipt_long, Icons.verified_user_outlined, Icons.payments_outlined, Icons.settings_outlined];
    return Scaffold(
      appBar: AppBar(title: Text('MealGo Admin · ${titles[index]}')),
      body: IndexedStack(index: index, children: const [
        _Overview(), _Orders(), _Approvals(), _Finance(), _Settings(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: List.generate(titles.length, (i) => NavigationDestination(icon: Icon(icons[i]), label: titles[i])),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: const [
    Text('Platform overview', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
    Text('Sample dashboard only. No live customer or financial data.'),
    SizedBox(height: 16),
    Row(children: [Expanded(child: _Metric('Orders today', '0')), SizedBox(width: 10), Expanded(child: _Metric('Active riders', '0'))]),
    Row(children: [Expanded(child: _Metric('Merchants', '0')), SizedBox(width: 10), Expanded(child: _Metric('Open issues', '0'))]),
    Card(child: ListTile(leading: Icon(Icons.health_and_safety), title: Text('System status'), subtitle: Text('Connect monitoring and API health checks for live status.'))),
  ]);
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label), Text(value, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold))])));
}

class _Orders extends StatelessWidget {
  const _Orders();
  @override
  Widget build(BuildContext context) => const _Placeholder(title: 'Order operations', detail: 'Search, inspect, refund and intervene in orders after secure admin APIs are implemented.');
}
class _Approvals extends StatelessWidget {
  const _Approvals();
  @override
  Widget build(BuildContext context) => const _Placeholder(title: 'Merchant & rider approvals', detail: 'Review business documents, rider verification and approval history.');
}
class _Finance extends StatelessWidget {
  const _Finance();
  @override
  Widget build(BuildContext context) => const _Placeholder(title: 'Finance & reconciliation', detail: 'Review settlements, wallet ledger, payment callbacks and refunds. No live money data is shown.');
}
class _Settings extends StatelessWidget {
  const _Settings();
  @override
  Widget build(BuildContext context) => const _Placeholder(title: 'Administration settings', detail: 'Role permissions, audit log, service configuration and support queues.');
}
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title, required this.detail});
  final String title, detail;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 12), Card(child: Padding(padding: const EdgeInsets.all(18), child: Text(detail))), const SizedBox(height: 8), const Text('Module placeholder — not connected to production services.')]);
}
