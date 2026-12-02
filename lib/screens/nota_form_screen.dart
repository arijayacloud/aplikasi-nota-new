import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/currency_formatter.dart';
import '../models/nota_data.dart';
import '../widgets/nota_sheet.dart';
import 'nota_preview_screen.dart';

class _ItemEntry {
  final name = TextEditingController();
  final qty = TextEditingController(text: '1');
  final price = TextEditingController();

  int get quantity => int.tryParse(qty.text.trim()) ?? 0;
  int get unitPrice => int.tryParse(price.text.trim()) ?? 0;
  int get subtotal => quantity * unitPrice;

  void dispose() {
    name.dispose();
    qty.dispose();
    price.dispose();
  }
}

class NotaFormScreen extends StatefulWidget {
  const NotaFormScreen({super.key});

  @override
  State<NotaFormScreen> createState() => _NotaFormScreenState();
}

class _NotaFormScreenState extends State<NotaFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Penjual
  final _storeName = TextEditingController();
  final _storeTagline = TextEditingController();
  final _storeAddress = TextEditingController();
  final _storeContact = TextEditingController();

  // Pelanggan
  final _customerName = TextEditingController();
  final _customerAddress = TextEditingController();
  final _customerContact = TextEditingController();

  // Nota
  late final TextEditingController _invoice;
  final _paymentMethod = TextEditingController(text: 'Tunai / Cash');
  final _discount = TextEditingController(text: '0');
  final _shipping = TextEditingController(text: '0');
  final _note = TextEditingController();

  final List<_ItemEntry> _items = [_ItemEntry()];
  DateTime _date = DateTime.now();
  String _status = AppConstants.statusPaid;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final d = '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    final seq = now.millisecondsSinceEpoch.toString();
    _invoice = TextEditingController(
        text: 'INV/$d/${seq.substring(seq.length - 3)}');
  }

  @override
  void dispose() {
    for (final c in [
      _storeName,
      _storeTagline,
      _storeAddress,
      _storeContact,
      _customerName,
      _customerAddress,
      _customerContact,
      _invoice,
      _paymentMethod,
      _discount,
      _shipping,
      _note,
    ]) {
      c.dispose();
    }
    for (final e in _items) {
      e.dispose();
    }
    super.dispose();
  }

  int get _subtotal => _items.fold(0, (s, e) => s + e.subtotal);
  int get _disc => int.tryParse(_discount.text.trim()) ?? 0;
  int get _ship => int.tryParse(_shipping.text.trim()) ?? 0;
  int get _grandTotal => (_subtotal - _disc + _ship).clamp(0, 1 << 52);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _reset() {
    setState(() {
      for (final c in [
        _storeName,
        _storeTagline,
        _storeAddress,
        _storeContact,
        _customerName,
        _customerAddress,
        _customerContact,
        _note,
      ]) {
        c.clear();
      }
      _discount.text = '0';
      _shipping.text = '0';
      _paymentMethod.text = 'Tunai / Cash';
      _status = AppConstants.statusPaid;
      _date = DateTime.now();
      for (final e in _items) {
        e.dispose();
      }
      _items
        ..clear()
        ..add(_ItemEntry());
    });
  }

  NotaData _buildData() {
    return NotaData(
      storeName:
          _storeName.text.trim().isEmpty ? 'Nama Toko' : _storeName.text.trim(),
      storeTagline: _storeTagline.text,
      storeAddress: _storeAddress.text,
      storeContact: _storeContact.text,
      customerName: _customerName.text,
      customerAddress: _customerAddress.text,
      customerContact: _customerContact.text,
      invoiceNumber: _invoice.text.trim(),
      date: _date,
      paymentMethod: _paymentMethod.text,
      paymentStatus: _status,
      items: _items
          .map((e) => NotaItem(
                name: e.name.text.trim(),
                quantity: e.quantity,
                unitPrice: e.unitPrice,
              ))
          .toList(),
      discount: _disc,
      shippingCost: _ship,
      note: _note.text,
    );
  }

  void _preview() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => NotaPreviewScreen(data: _buildData())),
    );
  }

  Widget _livePreview() {
    return Container(
      color: const Color(0xFFE9EDF2),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pratinjau Kertas A4 (210 x 297 mm)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.fitWidth,
              child: NotaSheet(data: _buildData(), printedAt: DateTime.now()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const gap = SizedBox(height: 12);

    final form = Form(
        key: _formKey,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            _section('Data Toko'),
            TextFormField(
              controller: _storeName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Nama Toko *', prefixIcon: Icon(Icons.store)),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            gap,
            TextFormField(
              controller: _storeTagline,
              decoration: const InputDecoration(
                  labelText: 'Keterangan Usaha (opsional)',
                  hintText: 'Grosir & Eceran Perlengkapan Usaha'),
            ),
            gap,
            TextFormField(
              controller: _storeAddress,
              decoration: const InputDecoration(
                  labelText: 'Alamat Toko (opsional)',
                  prefixIcon: Icon(Icons.place_outlined)),
            ),
            gap,
            TextFormField(
              controller: _storeContact,
              decoration: const InputDecoration(
                  labelText: 'Kontak / Rekening (opsional)',
                  hintText: 'Telp/WA: 0812-... | BCA: 123-... a.n Toko',
                  prefixIcon: Icon(Icons.phone_outlined)),
            ),

            _section('Data Pelanggan'),
            TextFormField(
              controller: _customerName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Nama Pelanggan',
                  hintText: 'Kosongkan jika Pelanggan Umum',
                  prefixIcon: Icon(Icons.person_outline)),
            ),
            gap,
            TextFormField(
              controller: _customerAddress,
              decoration: const InputDecoration(
                  labelText: 'Alamat Pelanggan (opsional)'),
            ),
            gap,
            TextFormField(
              controller: _customerContact,
              decoration: const InputDecoration(
                  labelText: 'Telp/WA Pelanggan (opsional)'),
            ),

            _section('Info Nota'),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _invoice,
                    decoration: const InputDecoration(
                        labelText: 'No. Nota *', prefixIcon: Icon(Icons.tag)),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                          labelText: 'Tanggal',
                          prefixIcon: Icon(Icons.calendar_today, size: 18)),
                      child: Text(CurrencyFormatter.formatDateOnly(_date),
                          style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                ),
              ],
            ),
            gap,
            TextFormField(
              controller: _paymentMethod,
              decoration: const InputDecoration(
                  labelText: 'Metode Bayar',
                  hintText: 'Tunai / Transfer / dll',
                  prefixIcon: Icon(Icons.payments_outlined)),
            ),
            gap,
            const Text('Status Pembayaran',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: AppConstants.paymentStatuses
                  .map((s) => ButtonSegment(value: s, label: Text(s)))
                  .toList(),
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),

            _section('Daftar Barang / Jasa'),
            ...List.generate(_items.length, (i) {
              final e = _items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: cs.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: cs.secondaryContainer,
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: cs.onSecondaryContainer)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: e.name,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: const InputDecoration(
                                  labelText: 'Nama Barang / Uraian *',
                                  isDense: true),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Nama barang wajib diisi'
                                  : null,
                            ),
                          ),
                          if (_items.length > 1)
                            IconButton(
                              tooltip: 'Hapus Baris',
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => setState(() {
                                _items.removeAt(i).dispose();
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: e.qty,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              decoration: const InputDecoration(
                                  labelText: 'Jumlah *', isDense: true),
                              onChanged: (_) => setState(() {}),
                              validator: (v) =>
                                  (int.tryParse(v ?? '') ?? 0) <= 0
                                      ? 'Min 1'
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 4,
                            child: TextFormField(
                              controller: e.price,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              decoration: const InputDecoration(
                                  labelText: 'Harga Satuan (Rp) *',
                                  isDense: true),
                              onChanged: (_) => setState(() {}),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Subtotal: ${CurrencyFormatter.formatRupiah(e.subtotal)}',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: cs.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _items.add(_ItemEntry())),
                icon: const Icon(Icons.add_circle_outline, size: 20),
                label: const Text('Tambah Baris'),
              ),
            ),

            _section('Biaya Tambahan & Catatan'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _discount,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                        labelText: 'Diskon (Rp)',
                        prefixIcon: Icon(Icons.discount_outlined, size: 18)),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _shipping,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                        labelText: 'Ongkir (Rp)',
                        prefixIcon:
                            Icon(Icons.local_shipping_outlined, size: 18)),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            gap,
            TextFormField(
              controller: _note,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  hintText:
                      'Barang yang sudah dibeli tidak dapat ditukar kecuali ada perjanjian sebelumnya.'),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('GRAND TOTAL',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Text(CurrencyFormatter.formatRupiah(_grandTotal),
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: cs.primary)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            FilledButton.icon(
              onPressed: _preview,
              icon: const Icon(Icons.receipt_long),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Buat Nota',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Nota Penjualan'),
        actions: [
          TextButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Baru'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth < 1000) return form;
          return Row(
            children: [
              Expanded(flex: 5, child: form),
              Expanded(flex: 6, child: _livePreview()),
            ],
          );
        },
      ),
    );
  }
}
