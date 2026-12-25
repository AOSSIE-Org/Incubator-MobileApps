import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import 'theme.dart';

/// One value from the letter, next to the place it was read from.
class FactCard extends StatelessWidget {
  const FactCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.emptyText,
    required this.checked,
    required this.onChecked,
    required this.onChange,
    required this.onClear,
    this.detail,
    this.warning,
    this.crop,
    this.alternatives = const {},
  });

  final IconData icon;
  final String title;
  final String? value;
  final String? detail;
  final String emptyText;
  final String? warning;
  final Widget? crop;

  /// Whether the user has confirmed the value.
  final bool checked;
  final VoidCallback onChecked;
  final VoidCallback onChange;
  final VoidCallback onClear;

  /// Other values from the letter, and what choosing them does.
  final Map<String, VoidCallback> alternatives;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final value = this.value;
    final quiet = theme.textTheme.bodyMedium!.copyWith(
      color: colors.onSurfaceVariant,
    );
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: cardRadius,
        side: checked
            ? BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5))
            : const BorderSide(color: brandAmber, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(icon, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                if (value != null)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: checked
                        ? Icon(
                            Icons.check_circle_rounded,
                            key: const ValueKey('checked'),
                            size: 28,
                            color: colors.primary,
                            semanticLabel: '$title checked',
                          )
                        : const _CheckThis(),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (value == null)
              Text(emptyText, style: quiet)
            else ...[
              Text(value, style: theme.textTheme.headlineMedium),
              if (detail != null) Text(detail!, style: quiet),
            ],
            if (crop != null) ...[
              const SizedBox(height: 14),
              Text('In your letter', style: theme.textTheme.labelMedium),
              const SizedBox(height: 6),
              crop!,
            ],
            if (warning != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: brandAmber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded),
                    const SizedBox(width: 10),
                    Expanded(child: Text(warning!)),
                  ],
                ),
              ),
            ],
            if (value != null && !checked) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick().ignore();
                    onChecked();
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text('$title is right'),
                ),
              ),
            ],
            const SizedBox(height: 4),
            // Lines the button texts up with the text above.
            Transform.translate(
              offset: const Offset(-12, 0),
              child: Wrap(
                children: [
                  TextButton(
                    onPressed: onChange,
                    child: Text(value == null ? 'Add' : 'Change'),
                  ),
                  if (value != null)
                    TextButton(onPressed: onClear, child: const Text('Remove')),
                ],
              ),
            ),
            if (alternatives.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Also in this letter', style: theme.textTheme.labelMedium),
              const SizedBox(height: 2),
              Wrap(
                spacing: 8,
                children: [
                  for (final MapEntry(key: label, value: choose)
                      in alternatives.entries)
                    ActionChip(label: Text(label), onPressed: choose),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckThis extends StatelessWidget {
  const _CheckThis();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: brandAmber,
      shape: StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Text(
        'Please check',
        style: Theme.of(
          context,
        ).textTheme.labelMedium!.copyWith(color: onAmber),
      ),
    ),
  );
}
