/// Mengubah angka menjadi kalimat rupiah, contoh:
/// 545000 -> "Lima Ratus Empat Puluh Lima Ribu Rupiah"
String terbilangRupiah(int amount) {
  if (amount == 0) return 'Nol Rupiah';
  return '${_title(_say(amount).trim())} Rupiah';
}

const _units = [
  '',
  'satu',
  'dua',
  'tiga',
  'empat',
  'lima',
  'enam',
  'tujuh',
  'delapan',
  'sembilan',
  'sepuluh',
  'sebelas',
];

String _say(int n) {
  if (n < 12) return _units[n];
  if (n < 20) return '${_units[n - 10]} belas';
  if (n < 100) return '${_units[n ~/ 10]} puluh ${_say(n % 10)}';
  if (n < 200) return 'seratus ${_say(n - 100)}';
  if (n < 1000) return '${_units[n ~/ 100]} ratus ${_say(n % 100)}';
  if (n < 2000) return 'seribu ${_say(n - 1000)}';
  if (n < 1000000) return '${_say(n ~/ 1000)} ribu ${_say(n % 1000)}';
  if (n < 1000000000) return '${_say(n ~/ 1000000)} juta ${_say(n % 1000000)}';
  if (n < 1000000000000) {
    return '${_say(n ~/ 1000000000)} miliar ${_say(n % 1000000000)}';
  }
  return '${_say(n ~/ 1000000000000)} triliun ${_say(n % 1000000000000)}';
}

String _title(String s) => s
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .map((w) => w[0].toUpperCase() + w.substring(1))
    .join(' ');
