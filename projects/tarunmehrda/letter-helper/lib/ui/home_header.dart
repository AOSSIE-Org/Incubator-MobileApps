import 'package:flutter/material.dart';

import '../data/letter.dart';
import 'envelope.dart';
import 'format.dart';
import 'theme.dart';

/// What is still open, at a glance.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.letters, required this.today});

  final List<Letter> letters;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final open = letters.where((letter) => !letter.done).toList();
    final totals = <String, int>{};
    for (final letter in open) {
      if (letter.amountMinor case final amount?) {
        totals.update(
          letter.currency,
          (sum) => sum + amount,
          ifAbsent: () => amount,
        );
      }
    }
    final dates = [for (final letter in open) ?letter.due]..sort();
    final late = dates.where((due) => daysUntil(due, today) < 0).length;
    final next = dates.where((due) => daysUntil(due, today) >= 0).firstOrNull;
    final (label, headline) = switch (open.length) {
      0 => ('All letters', 'Nothing left to do'),
      _ when totals.isNotEmpty => (
        'Still to pay',
        [
          for (final MapEntry(key: currency, value: sum) in totals.entries)
            formatAmount(sum, currency),
        ].join(' + '),
      ),
      1 => ('Still open', '1 letter'),
      final count => ('Still open', '$count letters'),
    };
    return EnvelopePanel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: text.titleMedium!.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  headline,
                  style: text.displaySmall!.copyWith(color: Colors.white),
                ),
              ),
            ),
            if (late > 0 || next != null) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (late > 0)
                    _Pill(
                      icon: Icons.priority_high_rounded,
                      text: late == 1 ? '1 is late' : '$late are late',
                      color: brandAmber,
                      onColor: onAmber,
                    ),
                  if (next != null)
                    _Pill(
                      icon: Icons.event_rounded,
                      text: 'Next: ${formatDate(next)}',
                      color: brandDeepTeal,
                      onColor: Colors.white,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.text,
    required this.color,
    required this.onColor,
  });

  final IconData icon;
  final String text;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(10, 7, 14, 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: onColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.labelLarge!.copyWith(color: onColor),
            ),
          ),
        ],
      ),
    ),
  );
}
