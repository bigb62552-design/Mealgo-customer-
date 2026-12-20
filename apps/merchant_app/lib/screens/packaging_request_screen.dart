import 'package:flutter/material.dart';
import '../services/merchant_api.dart';

class PackagingRequestScreen extends StatefulWidget {
  const PackagingRequestScreen({super.key});
  @override
  State<PackagingRequestScreen> createState() => _PackagingRequestScreenState();
}

class _PackagingRequestScreenState extends State<PackagingRequestScreen> {
  int quantity = 100;
  bool paperBags = true, mealBoxes = true, cups = false;
  bool loading = true, submitting = false;
  String? error;
  List<Map<String, dynamic>> requests = [];

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final rows = await MerchantApi.instance.packagingRequests();
      if (mounted) setState(() => requests = rows);
    } catch (e) {
      if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> submit() async {
    if (!paperBags && !mealBoxes && !cups) return;
    setState(() => submitting = true);
    try {
      await MerchantApi.instance.createPackagingRequest(
        paperBagsQty: paperBags ? quantity : 0,
        mealBoxesQty: mealBoxes ? quantity : 0,
        drinkCupsQty: cups ? quantity : 0,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Packaging request sent to MealGo.')));
      await load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally { if (mounted) setState(() => submitting = false); }
  }

  String statusLabel(String value) => switch (value) {
    'submitted' => 'Submitted', 'reviewing' => 'Under review',
    'approved' => 'Approved', 'fulfilled' => 'Fulfilled',
    'rejected' => 'Rejected', 'cancelled' => 'Cancelled',
    _ => value.replaceAll('_', ' '),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MealGo packaging'),
      actions: [IconButton(onPressed: loading ? null : load, icon: const Icon(Icons.refresh))]),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Request branded packaging', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      const Text('Chagua aina na idadi ya vifungashio. Ombi litatumwa moja kwa moja kwa mfumo wa MealGo.'),
      const SizedBox(height: 18),
      const Text('Packaging types', style: TextStyle(fontWeight: FontWeight.bold)),
      CheckboxListTile(value: paperBags, onChanged: (v) => setState(() => paperBags = v ?? false), title: const Text('Paper carry bags')),
      CheckboxListTile(value: mealBoxes, onChanged: (v) => setState(() => mealBoxes = v ?? false), title: const Text('Meal boxes')),
      CheckboxListTile(value: cups, onChanged: (v) => setState(() => cups = v ?? false), title: const Text('Drink cups')),
      const Divider(),
      const Text('Quantity per selected type', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      SegmentedButton<int>(
        segments: const [ButtonSegment(value: 50, label: Text('50')), ButtonSegment(value: 100, label: Text('100')),
          ButtonSegment(value: 250, label: Text('250')), ButtonSegment(value: 500, label: Text('500'))],
        selected: {quantity}, onSelectionChanged: (values) => setState(() => quantity = values.first),
      ),
      const SizedBox(height: 18),
      FilledButton(onPressed: submitting || (!paperBags && !mealBoxes && !cups) ? null : submit,
        child: Text(submitting ? 'Sending…' : 'Submit packaging request')),
      const SizedBox(height: 28),
      const Text('Request history', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      if (loading) const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator())),
      if (!loading && error != null) ListTile(leading: const Icon(Icons.cloud_off_outlined), title: Text(error!),
        trailing: TextButton(onPressed: load, child: const Text('Retry'))),
      if (!loading && error == null && requests.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No packaging requests yet.')),
      ...requests.map((request) => Card(child: ListTile(
        title: Text(statusLabel('${request['status'] ?? 'submitted'}')),
        subtitle: Text('Bags: ${request['paperBagsQty'] ?? 0} • Boxes: ${request['mealBoxesQty'] ?? 0} • Cups: ${request['drinkCupsQty'] ?? 0}'),
        trailing: const Icon(Icons.inventory_2_outlined),
      ))),
    ]),
  );
}
