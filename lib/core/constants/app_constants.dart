class AppConstants {
  AppConstants._();

  static const String appName = 'Nota Penjualan';

  // Status pembayaran standar
  static const String statusPaid = 'Lunas';
  static const String statusDownPayment = 'DP';
  static const String statusUnpaid = 'Belum Lunas';

  static const List<String> paymentStatuses = [
    statusPaid,
    statusDownPayment,
    statusUnpaid,
  ];
}