import 'package:isar_community/isar.dart';
import 'package:share_plus/share_plus.dart';

import '../../customers/data/customer.dart';
import '../../payments/data/payment.dart';
import '../data/sale.dart';
import '../data/sale_item.dart';

class ReceiptService {
  ReceiptService(this.isar);

  final Isar isar;

  Future<String> buildSaleReceipt(Sale sale) async {
    final items = await isar.saleItems
        .filter()
        .saleIdEqualTo(sale.id)
        .findAll();

    Customer? customer;
    if (sale.customerId != null) {
      customer = await isar.customers.get(sale.customerId!);
    }

    final buffer = StringBuffer()
      ..writeln('CONTROL DE VENTAS')
      ..writeln('Recibo: ${sale.number}')
      ..writeln(
        'Fecha: ${sale.createdAt.day}/${sale.createdAt.month}/${sale.createdAt.year} '
        '${sale.createdAt.hour.toString().padLeft(2, '0')}:${sale.createdAt.minute.toString().padLeft(2, '0')}',
      );

    if (customer != null) {
      buffer.writeln('Cliente: ${customer.name}');
    }

    buffer
      ..writeln('--------------------------------')
      ..writeln('DETALLE');

    for (final item in items) {
      buffer.writeln(
        '${item.productNameSnapshot} x ${item.quantityMinor} = ${_format(item.subtotalMinor)}',
      );
    }

    final pending = sale.totalMinor - sale.paidMinor;
    buffer
      ..writeln('--------------------------------')
      ..writeln('Subtotal: ${_format(sale.subtotalMinor)}')
      ..writeln('Descuento: ${_format(sale.discountMinor)}')
      ..writeln('TOTAL: ${_format(sale.totalMinor)}')
      ..writeln('Pagado: ${_format(sale.paidMinor)}')
      ..writeln('Pendiente: ${_format(pending)}')
      ..writeln('Estado: ${sale.status == 1 ? 'Cancelada' : pending == 0 ? 'Pagada' : 'Fiado'}');

    return buffer.toString();
  }

  Future<String> buildPaymentReceipt(Payment payment) async {
    final customer = await isar.customers.get(payment.customerId);
    final buffer = StringBuffer()
      ..writeln('CONTROL DE VENTAS')
      ..writeln('COMPROBANTE DE ABONO')
      ..writeln(
        'Fecha: ${payment.createdAt.day}/${payment.createdAt.month}/${payment.createdAt.year} '
        '${payment.createdAt.hour.toString().padLeft(2, '0')}:${payment.createdAt.minute.toString().padLeft(2, '0')}',
      )
      ..writeln('Cliente: ${customer?.name ?? 'No registrado'}')
      ..writeln('Monto abonado: ${_format(payment.amountMinor)}');

    if (payment.note?.trim().isNotEmpty == true) {
      buffer.writeln('Nota: ${payment.note}');
    }

    return buffer.toString();
  }

  Future<void> shareText(String text) async {
    await SharePlus.instance.share(
      ShareParams(text: text),
    );
  }

  String _format(int minor) {
    return '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')} CUP';
  }
}
