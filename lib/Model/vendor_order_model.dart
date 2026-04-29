class VendorOrder {
  final String orderId;
  final String customerName;
  final String productName;
  final double amount;
  final DateTime orderDate;
  final String status;
  final int quantity;

  VendorOrder({
    required this.orderId,
    required this.customerName,
    required this.productName,
    required this.amount,
    required this.orderDate,
    required this.status,
    required this.quantity,
  });
}