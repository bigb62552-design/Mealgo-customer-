class CustomerOrderSummary {
  const CustomerOrderSummary({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.totalTzs,
    required this.createdAt,
    required this.merchantName,
    required this.branchName,
    required this.itemCount,
  });

  final String id;
  final String orderNumber;
  final String status;
  final int totalTzs;
  final DateTime? createdAt;
  final String merchantName;
  final String branchName;
  final int itemCount;

  factory CustomerOrderSummary.fromJson(Map<String, dynamic> json) => CustomerOrderSummary(
        id: '${json['id'] ?? ''}',
        orderNumber: '${json['orderNumber'] ?? ''}',
        status: '${json['status'] ?? 'unknown'}',
        totalTzs: _asInt(json['totalTzs']),
        createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
        merchantName: '${json['merchantName'] ?? ''}',
        branchName: '${json['branchName'] ?? ''}',
        itemCount: _asInt(json['itemCount']),
      );
}

class CustomerOrderItem {
  const CustomerOrderItem({
    required this.id,
    required this.mealName,
    required this.unitPriceTzs,
    required this.quantity,
    required this.lineTotalTzs,
    this.mealId,
  });

  final String id;
  final String? mealId;
  final String mealName;
  final int unitPriceTzs;
  final int quantity;
  final int lineTotalTzs;

  factory CustomerOrderItem.fromJson(Map<String, dynamic> json) => CustomerOrderItem(
        id: '${json['id'] ?? ''}',
        mealId: json['mealId'] as String?,
        mealName: '${json['mealName'] ?? ''}',
        unitPriceTzs: _asInt(json['unitPriceTzs']),
        quantity: _asInt(json['quantity']),
        lineTotalTzs: _asInt(json['lineTotalTzs']),
      );
}

class CustomerOrderStatusEvent {
  const CustomerOrderStatusEvent({
    required this.newStatus,
    required this.createdAt,
    this.oldStatus,
    this.note,
  });

  final String? oldStatus;
  final String newStatus;
  final String? note;
  final DateTime? createdAt;

  factory CustomerOrderStatusEvent.fromJson(Map<String, dynamic> json) => CustomerOrderStatusEvent(
        oldStatus: json['oldStatus'] as String?,
        newStatus: '${json['newStatus'] ?? 'unknown'}',
        note: json['note'] as String?,
        createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
      );
}

class CustomerOrderDetail {
  const CustomerOrderDetail({
    required this.summary,
    required this.deliveryAddress,
    required this.subtotalTzs,
    required this.deliveryFeeTzs,
    required this.discountTzs,
    required this.taxTzs,
    required this.items,
    required this.statusHistory,
    this.customerNote,
    this.scheduledFor,
  });

  final CustomerOrderSummary summary;
  final Map<String, dynamic> deliveryAddress;
  final int subtotalTzs;
  final int deliveryFeeTzs;
  final int discountTzs;
  final int taxTzs;
  final List<CustomerOrderItem> items;
  final List<CustomerOrderStatusEvent> statusHistory;
  final String? customerNote;
  final DateTime? scheduledFor;

  factory CustomerOrderDetail.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    final history = json['statusHistory'];
    final order = json['order'];
    final address = order is Map<String, dynamic> ? order['deliveryAddress'] : null;
    if (order is! Map<String, dynamic> || address is! Map<String, dynamic> ||
        items is! List || history is! List) {
      throw const FormatException('Incomplete order detail response');
    }
    final summary = CustomerOrderSummary(
      id: '${order['id'] ?? ''}',
      orderNumber: '${order['orderNumber'] ?? ''}',
      status: '${order['status'] ?? 'unknown'}',
      totalTzs: _asInt(order['totalTzs']),
      createdAt: DateTime.tryParse('${order['createdAt'] ?? ''}'),
      merchantName: '${order['merchantName'] ?? ''}',
      branchName: '${order['branchName'] ?? ''}',
      itemCount: items.length,
    );
    return CustomerOrderDetail(
      summary: summary,
      deliveryAddress: address,
      subtotalTzs: _asInt(order['subtotalTzs']),
      deliveryFeeTzs: _asInt(order['deliveryFeeTzs']),
      discountTzs: _asInt(order['discountTzs']),
      taxTzs: _asInt(order['taxTzs']),
      customerNote: order['customerNote'] as String?,
      scheduledFor: DateTime.tryParse('${order['scheduledFor'] ?? ''}'),
      items: items.whereType<Map<String, dynamic>>().map(CustomerOrderItem.fromJson).toList(growable: false),
      statusHistory: history.whereType<Map<String, dynamic>>().map(CustomerOrderStatusEvent.fromJson).toList(growable: false),
    );
  }
}

int _asInt(dynamic value) => value is num ? value.toInt() : int.tryParse('$value') ?? 0;
