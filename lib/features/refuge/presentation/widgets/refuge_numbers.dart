import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_count.dart';
import 'package:intl/intl.dart';

/// [number] as the app's language writes it, e.g. 1,227.
String refugeNumber(BuildContext context, int number) {
  final locale = Localizations.localeOf(context).toString();
  return NumberFormat.decimalPattern(
    NumberFormat.localeExists(locale) ? locale : 'en',
  ).format(number);
}

/// For text fields, always with the digits number keyboards type.
String refugeTyped(int number) =>
    NumberFormat.decimalPattern('en').format(number);

/// The number in a text field; 0 when it is empty.
int refugeParse(String text) =>
    int.tryParse(text.replaceAll(RegExp('[^0-9]'), '')) ?? 0;

/// Keeps digits only, and puts the commas in as they are typed.
class RefugeNumberFormatter extends TextInputFormatter {
  const RefugeNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.length > refugeMaxDigits) return oldValue;
    if (digits.isEmpty) return TextEditingValue.empty;
    final text = refugeTyped(int.parse(digits));
    // The cursor stays as many digits from the end as it was.
    var digitsAfter =
        newValue.selection.isValid
            ? newValue.text
                .substring(newValue.selection.end)
                .replaceAll(RegExp('[^0-9]'), '')
                .length
            : 0;
    var offset = text.length;
    while (offset > 0 && digitsAfter > 0) {
      offset--;
      if (text[offset] != ',') digitsAfter--;
    }
    // Never right after a comma, where a backspace would take nothing away.
    if (offset > 0 && text[offset - 1] == ',') offset--;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
