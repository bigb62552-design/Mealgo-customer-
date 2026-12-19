class DeliveryTask {
  const DeliveryTask({
    required this.id,
    required this.restaurant,
    required this.customer,
    required this.address,
    required this.distanceKm,
    required this.feeTzs,
    required this.status,
  });

  final String id;
  final String restaurant;
  final String customer;
  final String address;
  final double distanceKm;
  final int feeTzs;
  final String status;
}
