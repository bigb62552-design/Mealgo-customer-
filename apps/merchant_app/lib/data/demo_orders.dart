import '../models/merchant_order.dart';
const demoOrders = <MerchantOrder>[
  MerchantOrder(id:'MG-2401',customer:'Asha M.',items:['Chicken burger × 1','Chips large × 1','Passion juice × 1'],totalTzs:18500,status:MerchantOrderStatus.newOrder),
  MerchantOrder(id:'MG-2398',customer:'Daniel P.',items:['Beef pizza medium × 1','Soda × 2'],totalTzs:26000,status:MerchantOrderStatus.preparing),
  MerchantOrder(id:'MG-2392',customer:'Neema J.',items:['Chicken biryani × 2'],totalTzs:22000,status:MerchantOrderStatus.ready),
];
