class CurrencyFormatter {
  CurrencyFormatter._();

  static const List<String> _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// 545000 -> "545.000"
  static String number(num amount) {
    final negative = amount < 0;
    final digits = amount.abs().round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return '${negative ? '-' : ''}$buffer';
  }

  /// 545000 -> "Rp 545.000"
  static String formatRupiah(num amount) => 'Rp ${number(amount)}';

  /// 26 Oktober 2026
  static String formatDateLong(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// 26 Oktober 2026 22:02
  static String formatDateTime(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${formatDateLong(d)} $hh:$mm';
  }

  static String formatDateOnly(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
