import 'package:flutter/material.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: const [
      Text('Earnings', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      SizedBox(height: 16),
      Card(child: Padding(
        padding: EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Mapato ya leo'),
          SizedBox(height: 8),
          Text('TSh 0', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          Text('Takwimu za mfano; malipo halisi hayajaunganishwa.'),
        ]),
      )),
      ListTile(leading: Icon(Icons.history), title: Text('Transaction history'), subtitle: Text('Historia itaonekana baada ya backend kuunganishwa.')),
      ListTile(leading: Icon(Icons.account_balance), title: Text('Payout method'), subtitle: Text('Mobile money / bank setup — planned.')),
    ],
  );
}
