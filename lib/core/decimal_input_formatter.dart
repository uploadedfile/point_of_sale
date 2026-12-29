import 'package:flutter/services.dart';

class SignedDecimalInputFormatter extends TextInputFormatter {
  const SignedDecimalInputFormatter({this.allowDecimal = true});

  final bool allowDecimal;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll(',', '.');
    text = allowDecimal
        ? text.replaceAll(RegExp(r'[^0-9.-]'), '')
        : text.replaceAll(RegExp(r'[^0-9-]'), '');

    if (text.contains('-')) {
      text = text.startsWith('-') ? '-${text.substring(1).replaceAll('-', '')}' : text.replaceAll('-', '');
    }

    if (allowDecimal) {
      final parts = text.replaceFirst('-', '').split('.');
      if (parts.length > 2) {
        text = '${text.startsWith('-') ? '-' : ''}${parts.first}.${parts.sublist(1).join().replaceAll('.', '')}';
      }
      final separatorIndex = text.indexOf('.');
      if (separatorIndex >= 0) {
        final negative = text.startsWith('-');
        final unsigned = negative ? text.substring(1) : text;
        final unsignedParts = unsigned.split('.');
        var fraction = unsignedParts.length > 1
            ? unsignedParts.sublist(1).join('').replaceAll('.', '')
            : '';
        if (fraction.length > 2) fraction = fraction.substring(0, 2);
        text = '${negative ? '-' : ''}${unsignedParts.first}.$fraction';
      }
    }

    var cursor = newValue.selection.end.clamp(0, text.length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

class PositiveDecimalInputFormatter extends TextInputFormatter {
  const PositiveDecimalInputFormatter({this.maxDecimalDigits = 2});

  final int maxDecimalDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text
        .replaceAll(',', '.')
        .replaceAll(RegExp('[^0-9.]'), '');

    final separatorIndex = text.indexOf('.');
    if (separatorIndex >= 0) {
      final before = text.substring(0, separatorIndex);
      final after = text.substring(separatorIndex + 1).replaceAll('.', '');
      text = '$before.${after.length > maxDecimalDigits ? after.substring(0, maxDecimalDigits) : after}';
      if (text.startsWith('.')) text = '0$text';
    }

    if (text.isEmpty) return const TextEditingValue();

    var cursor = newValue.selection.end;
    cursor = cursor.clamp(0, text.length);

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}
