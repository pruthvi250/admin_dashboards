// ignore_for_file: file_names

class Order {
  final String orderId;
  final String patientName;
  final String testName;
  final DateTime date;
  final String status;

  Order({
    required this.orderId,
    required this.patientName,
    required this.testName,
    required this.date,
    required this.status,
  });
}