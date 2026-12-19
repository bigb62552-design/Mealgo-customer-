enum MerchantOrderStatus { newOrder, accepted, preparing, ready, completed, rejected }
class MerchantOrder {
  const MerchantOrder({required this.id, required this.customer, required this.items, required this.totalTzs, required this.status});
  final String id, customer;
  final List<String> items;
  final int totalTzs;
  final MerchantOrderStatus status;
  MerchantOrder copyWith({MerchantOrderStatus? status}) => MerchantOrder(id:id, customer:customer, items:items, totalTzs:totalTzs, status:status ?? this.status);
}
