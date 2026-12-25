import 'package:flutter/material.dart';

import '../config.dart';
import '../facts/find_amounts.dart';
import '../facts/find_dates.dart' show toWesternDigits;
import 'format.dart';

typedef EnteredAmount = ({int minorUnits, String currency});

class AmountDialog extends StatefulWidget {
  const AmountDialog({
    super.key,
    required this.minorUnits,
    required this.currency,
  });

  final int? minorUnits;
  final String currency;

  @override
  State<AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<AmountDialog> {
  late final _text = TextEditingController(
    text: switch (widget.minorUnits) {
      final amount? => (amount / 100).toStringAsFixed(2),
      null => '',
    },
  );
  late var _currency = widget.currency;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final minorUnits = parseMinorUnits(toWesternDigits(_text.text));
    if (minorUnits == null || minorUnits == 0) {
      setState(() => _error = 'Enter an amount, like 1250.00');
      return;
    }
    Navigator.pop(context, (minorUnits: minorUnits, currency: _currency));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Amount'),
    content: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButton<String>(
          value: _currency,
          items: [
            for (final currency in supportedCurrencies)
              DropdownMenuItem(
                value: currency,
                child: Text(currencySymbols[currency]!),
              ),
          ],
          onChanged: (currency) => setState(() => _currency = currency!),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _text,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(errorText: _error, errorMaxLines: 2),
            onSubmitted: (_) => _submit(),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(onPressed: _submit, child: const Text('OK')),
    ],
  );
}
