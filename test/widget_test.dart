import 'package:flutter_test/flutter_test.dart';
import 'package:receipt/core/utils/terbilang.dart';
import 'package:receipt/main.dart';
import 'package:receipt/services/app_status_service.dart';

void main() {
  test('terbilang rupiah', () {
    expect(terbilangRupiah(545000), 'Lima Ratus Empat Puluh Lima Ribu Rupiah');
    expect(terbilangRupiah(1000), 'Seribu Rupiah');
    expect(terbilangRupiah(0), 'Nol Rupiah');
  });

  test('AppStatus hanya aktif jika active == true', () {
    expect(AppStatus.fromJson({'active': true}).active, isTrue);
    expect(AppStatus.fromJson({'active': false}).active, isFalse);
    expect(AppStatus.fromJson({'active': 'true'}).active, isFalse);
    expect(AppStatus.fromJson({}).active, isFalse);
  });

  testWidgets('aktif: form nota tampil', (tester) async {
    await tester.pumpWidget(NotaPenjualanApp(
      statusChecker: () async => const AppStatus(active: true),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Buat Nota Penjualan'), findsOneWidget);
  });

  testWidgets('tidak aktif: aplikasi diblokir', (tester) async {
    await tester.pumpWidget(NotaPenjualanApp(
      statusChecker: () async => const AppStatus(active: false),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Aplikasi sedang tidak aktif'), findsOneWidget);
    expect(find.text('Buat Nota Penjualan'), findsNothing);
  });

  testWidgets('gagal jaringan: aplikasi tidak jalan', (tester) async {
    await tester.pumpWidget(NotaPenjualanApp(
      statusChecker: () async => throw Exception('offline'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Tidak dapat memeriksa status aplikasi'), findsOneWidget);
    expect(find.text('Buat Nota Penjualan'), findsNothing);
  });
}
