class NotaItem {
  final String name;
  final int quantity;
  final int unitPrice;

  const NotaItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  int get subtotal => quantity * unitPrice;
}

/// Seluruh data nota diisi manual oleh pengguna (tanpa data master).
class NotaData {
  // Penjual
  final String storeName;
  final String storeTagline;
  final String storeAddress;
  final String storeContact; // contoh: "Telp/WA: 0812-... | BCA: ..."

  // Pelanggan
  final String customerName;
  final String customerAddress;
  final String customerContact;

  // Nota
  final String invoiceNumber;
  final DateTime date;
  final String paymentMethod;
  final String paymentStatus;
  final List<NotaItem> items;
  final int discount;
  final int shippingCost;
  final String note;

  const NotaData({
    required this.storeName,
    this.storeTagline = '',
    this.storeAddress = '',
    this.storeContact = '',
    required this.customerName,
    this.customerAddress = '',
    this.customerContact = '',
    required this.invoiceNumber,
    required this.date,
    this.paymentMethod = '',
    required this.paymentStatus,
    required this.items,
    this.discount = 0,
    this.shippingCost = 0,
    this.note = '',
  });

  int get subtotal => items.fold(0, (sum, i) => sum + i.subtotal);

  int get grandTotal {
    final total = subtotal - discount + shippingCost;
    return total < 0 ? 0 : total;
  }
}
