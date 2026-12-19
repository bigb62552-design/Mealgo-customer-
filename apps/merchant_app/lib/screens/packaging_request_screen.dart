import 'package:flutter/material.dart';

class PackagingRequestScreen extends StatefulWidget {
  const PackagingRequestScreen({super.key});

  @override
  State<PackagingRequestScreen> createState() => _PackagingRequestScreenState();
}

class _PackagingRequestScreenState extends State<PackagingRequestScreen> {
  int quantity = 100;
  bool paperBags = true;
  bool mealBoxes = true;
  bool cups = false;
  bool submitted = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MealGo packaging')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Request branded packaging', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      const Text('Chagua aina na idadi ya vifungashio unavyohitaji. Hii ni demo; ombi halitumwi kwa MealGo bado.'),
      const SizedBox(height: 18),
      const Text('Packaging types', style: TextStyle(fontWeight: FontWeight.bold)),
      CheckboxListTile(value: paperBags, onChanged: (v) => setState(() => paperBags = v ?? false), title: const Text('Paper carry bags')),
      CheckboxListTile(value: mealBoxes, onChanged: (v) => setState(() => mealBoxes = v ?? false), title: const Text('Meal boxes')),
      CheckboxListTile(value: cups, onChanged: (v) => setState(() => cups = v ?? false), title: const Text('Drink cups')),
      const Divider(),
      const Text('Estimated quantity', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      SegmentedButton<int>(
        segments: const [
          ButtonSegment(value: 50, label: Text('50')),
          ButtonSegment(value: 100, label: Text('100')),
          ButtonSegment(value: 250, label: Text('250')),
          ButtonSegment(value: 500, label: Text('500')),
        ],
        selected: {quantity},
        onSelectionChanged: (values) => setState(() => quantity = values.first),
      ),
      const SizedBox(height: 18),
      if (submitted)
        const Card(child: ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('Demo request prepared'), subtitle: Text('Hakuna ombi lililotumwa. API ya packaging bado inahitajika.'))),
      FilledButton(
        onPressed: (!paperBags && !mealBoxes && !cups) ? null : () => setState(() => submitted = true),
        child: const Text('Prepare packaging request'),
      ),
    ]),
  );
}
