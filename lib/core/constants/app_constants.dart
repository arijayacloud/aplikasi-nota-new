class AppConstants {
  AppConstants._();

  static const String appName = 'Nota Penjualan';

  // Aplikasi hanya berjalan bila endpoint ini mengembalikan "active": true.
  static const String appStatusUrl =
      'https://arijayasoftwarehouse.online/api/app-status/WgzDQmLZ8JoqNzjGSFcqkGXGi5P8Gvfh';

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