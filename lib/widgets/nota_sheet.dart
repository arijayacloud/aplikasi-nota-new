import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/terbilang.dart';
import '../models/nota_data.dart';

const _ink = Color(0xFF0F1B33);
const _muted = Color(0xFF5B6475);
const _panel = Color(0xFFF4F7FB);
const _line = Color(0xFFDCE2EA);
const _mono = TextStyle(
  fontFamily: 'Courier New',
  fontFamilyFallback: ['Consolas', 'monospace'],
);

/// Lebar logis nota. Tinggi mengikuti isi.
const double kNotaWidth = 720;

Color _statusColor(String status) {
  switch (status) {
    case AppConstants.statusPaid:
      return const Color(0xFF1E9E6A);
    case AppConstants.statusDownPayment:
      return const Color(0xFFD9822B);
    default:
      return const Color(0xFFD64545);
  }
}

class NotaSheet extends StatelessWidget {
  final NotaData data;
  final DateTime printedAt;

  const NotaSheet({super.key, required this.data, required this.printedAt});

  @override
  Widget build(BuildContext context) {
    final status = _statusColor(data.paymentStatus);

    return Container(
      width: kNotaWidth,
      constraints: const BoxConstraints(minHeight: kNotaWidth * 297 / 210),
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(40, 48, 40, 40),
      child: DefaultTextStyle(
        style: const TextStyle(color: _ink, fontSize: 13, height: 1.35),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(status),
                const SizedBox(height: 16),
                Container(height: 2.5, color: _ink),
                const SizedBox(height: 20),
                _customerBox(),
                const SizedBox(height: 18),
                // Stempel status di tengah tabel barang
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    _itemsTable(),
                    IgnorePointer(
                      child: Transform.rotate(
                        angle: -0.35,
                        child: _Stamp(
                          text: data.paymentStatus.toUpperCase(),
                          color: status,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _totals(),
                if (data.note.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('Catatan:',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    data.note.trim(),
                    style: const TextStyle(
                        fontStyle: FontStyle.italic, color: _muted, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 36),
                _signatures(),
                const SizedBox(height: 16),
                _footer(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(Color status) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: _ink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.storefront_outlined,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.storeName.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              height: 1.1),
                        ),
                        if (data.storeTagline.trim().isNotEmpty)
                          Text(
                            data.storeTagline.trim(),
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _muted),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (data.storeAddress.trim().isNotEmpty)
                Text(data.storeAddress.trim(),
                    style: const TextStyle(fontSize: 12, color: _muted)),
              if (data.storeContact.trim().isNotEmpty)
                Text(data.storeContact.trim(),
                    style: const TextStyle(fontSize: 12, color: _muted)),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _ink,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'NOTA PENJUALAN',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: 1),
              ),
            ),
            const SizedBox(height: 10),
            Text.rich(TextSpan(children: [
              const TextSpan(
                  text: 'No. Nota: ',
                  style: TextStyle(color: _muted, fontSize: 12)),
              TextSpan(
                  text: data.invoiceNumber,
                  style: _mono.copyWith(
                      fontWeight: FontWeight.w800, fontSize: 13)),
            ])),
            const SizedBox(height: 2),
            Text.rich(TextSpan(children: [
              const TextSpan(
                  text: 'Tanggal: ',
                  style: TextStyle(color: _muted, fontSize: 12)),
              TextSpan(
                  text: CurrencyFormatter.formatDateLong(data.date),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 12)),
            ])),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: status.withValues(alpha: 0.12),
                border: Border.all(color: status.withValues(alpha: 0.6)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                data.paymentStatus.toUpperCase(),
                style: TextStyle(
                    color: status, fontWeight: FontWeight.w800, fontSize: 11),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _customerBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _panel,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('KEPADA YTH. (PELANGGAN):',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _muted,
                        letterSpacing: 0.4)),
                const SizedBox(height: 6),
                Text(
                  data.customerName.trim().isEmpty
                      ? 'Pelanggan Umum'
                      : data.customerName.trim(),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800),
                ),
                if (data.customerAddress.trim().isNotEmpty)
                  Text(data.customerAddress.trim(),
                      style: const TextStyle(fontSize: 12, color: _muted)),
                if (data.customerContact.trim().isNotEmpty)
                  Text(data.customerContact.trim(),
                      style: const TextStyle(fontSize: 12, color: _muted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('INFORMASI TRANSAKSI:',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _muted,
                      letterSpacing: 0.4)),
              const SizedBox(height: 6),
              if (data.paymentMethod.trim().isNotEmpty)
                Text.rich(TextSpan(children: [
                  const TextSpan(
                      text: 'Metode Bayar: ',
                      style: TextStyle(fontSize: 12, color: _muted)),
                  TextSpan(
                      text: data.paymentMethod.trim(),
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800)),
                ])),
              Text(
                'Dicetak Pada: ${CurrencyFormatter.formatDateTime(printedAt)}',
                style: const TextStyle(fontSize: 12, color: _muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _itemsTable() {
    const head = TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 11,
        letterSpacing: 0.3);

    Widget cell(Widget child, {double? w, int? flex, Alignment? align}) {
      final c = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Align(alignment: align ?? Alignment.centerLeft, child: child),
      );
      return flex != null
          ? Expanded(flex: flex, child: c)
          : SizedBox(width: w, child: c);
    }

    final rows = <Widget>[
      Container(
        color: _ink,
        child: Row(children: [
          cell(const Text('NO', style: head), w: 48, align: Alignment.center),
          cell(const Text('NAMA BARANG / URAIAN', style: head), flex: 1),
          cell(const Text('JUMLAH', style: head),
              w: 80, align: Alignment.center),
          cell(const Text('HARGA (RP)', style: head),
              w: 110, align: Alignment.centerRight),
          cell(const Text('SUB TOTAL (RP)', style: head),
              w: 130, align: Alignment.centerRight),
        ]),
      ),
    ];

    for (var i = 0; i < data.items.length; i++) {
      final it = data.items[i];
      rows.add(Container(
        decoration: BoxDecoration(
          color: i.isEven ? Colors.white : _panel,
          border: const Border(top: BorderSide(color: _line)),
        ),
        child: Row(children: [
          cell(Text('${i + 1}', style: const TextStyle(color: _muted)),
              w: 48, align: Alignment.center),
          cell(Text(it.name, style: const TextStyle(fontSize: 12.5)), flex: 1),
          cell(Text('${it.quantity}', style: _mono.copyWith(fontSize: 12.5)),
              w: 80, align: Alignment.center),
          cell(
              Text(CurrencyFormatter.number(it.unitPrice),
                  style: _mono.copyWith(fontSize: 12.5)),
              w: 110,
              align: Alignment.centerRight),
          cell(
              Text(CurrencyFormatter.number(it.subtotal),
                  style: _mono.copyWith(
                      fontSize: 12.5, fontWeight: FontWeight.w800)),
              w: 130,
              align: Alignment.centerRight),
        ]),
      ));
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }

  Widget _totals() {
    Widget line(String label, String value, {Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: _muted)),
              Text(value,
                  style: _mono.copyWith(
                      fontSize: 12, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _panel,
              border: Border.all(color: _line),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TERBILANG:',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _muted,
                        letterSpacing: 0.4)),
                const SizedBox(height: 6),
                Text(
                  '# ${terbilangRupiah(data.grandTotal)} #',
                  style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 250,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: _line),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                line('Subtotal:', 'Rp ${CurrencyFormatter.number(data.subtotal)}'),
                if (data.discount > 0)
                  line('Diskon:', '- Rp ${CurrencyFormatter.number(data.discount)}',
                      color: const Color(0xFFD64545)),
                if (data.shippingCost > 0)
                  line('Ongkos Kirim:',
                      'Rp ${CurrencyFormatter.number(data.shippingCost)}'),
                const SizedBox(height: 6),
                Container(height: 2, color: _ink),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('GRAND TOTAL:',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13)),
                    Text('Rp ${CurrencyFormatter.number(data.grandTotal)}',
                        style: _mono.copyWith(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _signatures() {
    Widget col(String title, String who, {bool bold = false}) => Expanded(
          child: Column(
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: _muted)),
              const SizedBox(height: 56),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                padding: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: _ink, width: 1)),
                ),
                width: double.infinity,
                child: Text(
                  who,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 11,
                      color: bold ? _ink : _muted,
                      fontWeight: bold ? FontWeight.w800 : FontWeight.w400),
                ),
              ),
            ],
          ),
        );

    final customer = data.customerName.trim().isEmpty
        ? 'Pelanggan Umum'
        : data.customerName.trim();

    return Container(
      padding: const EdgeInsets.only(top: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          col('Tanda Terima / Pelanggan', '( $customer )'),
          col('Bagian Pengiriman / Gudang', '( Petugas Ekspedisi )'),
          col('Hormat Kami', data.storeName.toUpperCase(), bold: true),
        ],
      ),
    );
  }

  Widget _footer() {
    const s = TextStyle(fontSize: 9.5, color: Color(0xFF9AA3B2));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Nota ini merupakan dokumen sah transaksi',
            style: _mono.merge(s)),
        Text('Lembar 1: Asli (Pelanggan) / Lembar 2: Arsip',
            style: _mono.merge(s)),
      ],
    );
  }
}

class _Stamp extends StatelessWidget {
  final String text;
  final Color color;

  const _Stamp({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = color.withValues(alpha: 0.22);
    return CustomPaint(
      painter: _DashedRectPainter(c),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 12),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 64,
            fontWeight: FontWeight.w900,
            letterSpacing: 6,
            color: c,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  _DashedRectPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final rect = RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(10));
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 14), paint);
        d += 24;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter old) => old.color != color;
}
