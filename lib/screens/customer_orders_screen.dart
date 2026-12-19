import 'package:flutter/material.dart';

import '../models/customer_order.dart';
import '../services/customer_orders_api.dart';

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key, required this.api});
  final CustomerOrdersApi api;

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  late Future<CustomerOrderPage> _orders;

  @override
  void initState() {
    super.initState();
    _orders = widget.api.fetchOrders();
  }

  Future<void> _refresh() async {
    final next = widget.api.fetchOrders();
    setState(() => _orders = next);
    await next;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My orders')),
        body: FutureBuilder<CustomerOrderPage>(
          future: _orders,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 42),
                      const SizedBox(height: 12),
                      const Text('Orders could not be loaded. Check your connection and try again.', textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: () => setState(() => _orders = widget.api.fetchOrders()), child: const Text('Try again')),
                    ],
                  ),
                ),
              );
            }
            final orders = snapshot.data?.items ?? const <CustomerOrderSummary>[];
            if (orders.isEmpty) {
              return const Center(child: Text('You have no orders yet.'));
            }
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      title: Text(order.orderNumber, style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('${order.merchantName} • ${order.status.replaceAll('_', ' ')}\n${order.itemCount} items'),
                      isThreeLine: true,
                      trailing: Text('TSh ${order.totalTzs}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => CustomerOrderDetailScreen(api: widget.api, orderId: order.id),
                      )),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
}

class CustomerOrderDetailScreen extends StatelessWidget {
  const CustomerOrderDetailScreen({super.key, required this.api, required this.orderId});
  final CustomerOrdersApi api;
  final String orderId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Order details')),
        body: FutureBuilder<CustomerOrderDetail>(
          future: api.fetchOrder(orderId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Order details are unavailable.'));
            }
            final detail = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(detail.summary.orderNumber, style: Theme.of(context).textTheme.headlineSmall),
                Text('${detail.summary.merchantName} • ${detail.summary.status.replaceAll('_', ' ')}'),
                const SizedBox(height: 18),
                const Text('Delivery address', style: TextStyle(fontWeight: FontWeight.w800)),
                Text('${detail.deliveryAddress['addressText'] ?? 'Address unavailable'}'),
                const SizedBox(height: 18),
                const Text('Items', style: TextStyle(fontWeight: FontWeight.w800)),
                ...detail.items.map((item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.mealName),
                  subtitle: Text('Qty: ${item.quantity}'),
                  trailing: Text('TSh ${item.lineTotalTzs}'),
                )),
                const Divider(),
                _TotalRow(label: 'Subtotal', amount: detail.subtotalTzs),
                _TotalRow(label: 'Delivery', amount: detail.deliveryFeeTzs),
                _TotalRow(label: 'Discount', amount: detail.discountTzs),
                _TotalRow(label: 'Tax', amount: detail.taxTzs),
                _TotalRow(label: 'Total', amount: detail.summary.totalTzs, bold: true),
                if (detail.statusHistory.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text('Order progress', style: TextStyle(fontWeight: FontWeight.w800)),
                  ...detail.statusHistory.map((event) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(event.newStatus.replaceAll('_', ' ')),
                    subtitle: event.note == null ? null : Text(event.note!),
                  )),
                ],
              ],
            );
          },
        ),
      );
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.amount, this.bold = false});
  final String label;
  final int amount;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.normal)),
            Text('TSh $amount', style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.normal)),
          ],
        ),
      );
}
