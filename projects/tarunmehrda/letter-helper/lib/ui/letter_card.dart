import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config.dart';
import '../data/letter.dart';
import 'format.dart';
import 'theme.dart';

/// One saved letter in the list.
class LetterCard extends StatelessWidget {
  const LetterCard({
    super.key,
    required this.letter,
    required this.today,
    required this.onOpen,
    required this.onDone,
  });

  final Letter letter;
  final DateTime today;
  final VoidCallback onOpen;
  final ValueChanged<bool> onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final due = letter.due;
    final amount = letter.amountMinor;
    final late = due != null && !letter.done && daysUntil(due, today) < 0;
    return Card(
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              _CalendarLeaf(due: due, today: today, done: letter.done),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      letter.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: letter.done ? colors.onSurfaceVariant : null,
                        decoration: letter.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      letter.done
                          ? 'Done'
                          : due == null
                          ? 'No due date'
                          : dueText(due, today),
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: late ? colors.error : colors.onSurfaceVariant,
                        fontWeight: late ? FontWeight.w600 : null,
                      ),
                    ),
                    if (amount != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        formatAmount(amount, letter.currency),
                        style: theme.textTheme.titleLarge!.copyWith(
                          color: letter.done ? colors.onSurfaceVariant : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Transform.scale(
                scale: 1.25,
                child: Checkbox(
                  value: letter.done,
                  shape: const CircleBorder(),
                  semanticLabel: '${letter.title} is done',
                  onChanged: (done) => onDone(done!),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The due day as a page of a tear-off calendar. Its color shows the urgency;
/// the text next to it says the same in words.
class _CalendarLeaf extends StatelessWidget {
  const _CalendarLeaf({
    required this.due,
    required this.today,
    required this.done,
  });

  final DateTime? due;
  final DateTime today;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final due = this.due;
    final (band, onBand) = switch (due) {
      null => (colors.outlineVariant, colors.onSurfaceVariant),
      _ when done => (colors.outlineVariant, colors.onSurfaceVariant),
      _ when daysUntil(due, today) < 0 => (colors.error, colors.onError),
      _ when daysUntil(due, today) <= soonDays => (brandAmber, onAmber),
      _ => (brandTeal, Colors.white),
    };
    return Semantics(
      label: due == null ? null : formatDate(due),
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: Container(
          width: 60,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                color: band,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  due == null ? '' : DateFormat('MMM').format(due),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge!.copyWith(color: onBand),
                ),
              ),
              SizedBox(
                height: 44,
                child: Center(
                  child: due == null
                      ? Icon(
                          Icons.mail_outline_rounded,
                          color: colors.onSurfaceVariant,
                        )
                      : Text(
                          '${due.day}',
                          style: theme.textTheme.headlineMedium!.copyWith(
                            height: 1,
                            color: done ? colors.onSurfaceVariant : null,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
