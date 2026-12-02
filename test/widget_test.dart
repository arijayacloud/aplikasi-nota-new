import 'package:flutter_test/flutter_test.dart';
import 'package:receipt/core/utils/terbilang.dart';
import 'package:receipt/main.dart';

void main() {
  test('terbilang rupiah', () {
    expect(terbilangRupiah(545000), 'Lima Ratus Empat Puluh Lima Ribu Rupiah');
    expect(terbilangRupiah(1000), 'Seribu Rupiah');
    expect(terbilangRupiah(0), 'Nol Rupiah');
  });

  testWidgets('form nota tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const NotaPenjualanApp());
    expect(find.text('Buat Nota Penjualan'), findsOneWidget);
    expect(find.text('Nama Toko *'), findsOneWidget);
  });
}
