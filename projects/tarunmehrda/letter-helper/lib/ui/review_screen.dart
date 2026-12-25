import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../config.dart';
import '../data/letter.dart';
import '../facts/facts.dart';
import '../scan/page.dart';
import '../services.dart';
import 'amount_dialog.dart';
import 'fact_card.dart';
import 'format.dart';
import 'photo_crop.dart';
import 'theme.dart';

/// Where the user checks what was read, before anything is saved.
///
/// Closes with a message for the user, or null when nothing changed.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen.scanned(
    this.services, {
    super.key,
    required ScannedPage this.page,
    required LetterFacts this.facts,
  }) : letter = null;

  const ReviewScreen.saved(this.services, Letter this.letter, {super.key})
    : page = null,
      facts = null;

  final Services services;
  final ScannedPage? page;
  final LetterFacts? facts;
  final Letter? letter;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final TextEditingController _title;
  DateTime? _due;
  int? _amount;
  var _currency = defaultCurrency;
  int? _remindDaysBefore;

  /// What the reader suggested, for as long as the user has not changed it.
  FoundDate? _dueSource;
  FoundAmount? _amountSource;

  var _dueChecked = true;
  var _amountChecked = true;
  var _saving = false;
  var _saved = false;
  ui.Image? _photo;

  String get _photoPath => widget.letter?.photoPath ?? widget.page!.photoPath;

  @override
  void initState() {
    super.initState();
    if (widget.letter case final letter?) {
      _title = TextEditingController(text: letter.title);
      _due = letter.due;
      _amount = letter.amountMinor;
      _currency = letter.currency;
      _remindDaysBefore = letter.remindDaysBefore;
      return;
    }
    _title = TextEditingController(text: _suggestTitle(widget.page!.lines));
    if (widget.facts!.dueDate case final date?) _useDate(date);
    if (widget.facts!.amount case final amount?) _useAmount(amount);
    _loadPhoto();
  }

  @override
  void dispose() {
    _title.dispose();
    _photo?.dispose();
    // The photo was stored for this letter only.
    if (widget.letter == null && !_saved) File(_photoPath).delete().ignore();
    super.dispose();
  }

  Future<void> _loadPhoto() async {
    try {
      final bytes = await File(_photoPath).readAsBytes();
      final photo = await decodeImageFromList(bytes);
      if (mounted) {
        setState(() => _photo = photo);
      } else {
        photo.dispose();
      }
    } on Exception {
      // The values can still be checked against the letter itself.
    }
  }

  void _useDate(FoundDate found) {
    _setDue(found.date);
    _dueSource = found;
    _dueChecked = false;
  }

  void _setDue(DateTime? due) {
    _due = due;
    _dueSource = null;
    _dueChecked = true;
    final choices = _reminderChoices;
    if (!choices.contains(_remindDaysBefore)) {
      _remindDaysBefore = choices.contains(defaultReminderDays)
          ? defaultReminderDays
          : choices.lastOrNull;
    }
  }

  void _useAmount(FoundAmount found) {
    _amount = found.minorUnits;
    _currency = found.currency ?? defaultCurrency;
    _amountSource = found;
    _amountChecked = false;
  }

  /// Reminders that are still in the future.
  List<int> get _reminderChoices => [
    if (_due case final due?)
      for (final days in reminderDayChoices)
        if (reminderTimeFor(due, days).isAfter(widget.services.now())) days,
  ];

  Future<void> _pickDate() async {
    final now = widget.services.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2199, 12, 31),
    );
    if (picked != null && mounted) setState(() => _setDue(picked));
  }

  Future<void> _editAmount() async {
    final edited = await showDialog<EnteredAmount>(
      context: context,
      builder: (_) => AmountDialog(minorUnits: _amount, currency: _currency),
    );
    if (edited == null || !mounted) return;
    setState(() {
      _amount = edited.minorUnits;
      _currency = edited.currency;
      _amountSource = null;
      _amountChecked = true;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final services = widget.services;
    final title = _title.text.trim();
    try {
      final letter = await services.store.save(
        Letter(
          id: widget.letter?.id,
          title: title.isEmpty ? 'Letter' : title,
          photoPath: _photoPath,
          due: _due,
          amountMinor: _amount,
          currency: _currency,
          remindDaysBefore: _remindDaysBefore,
          done: widget.letter?.done ?? false,
        ),
      );
      _saved = true;
      final time = letter.done ? null : letter.reminderTime;
      final String message;
      if (!await _setReminder(letter)) {
        message =
            'Saved, but without a reminder. Allow notifications for '
            'Letter Helper in your phone settings, then save again.';
      } else if (time != null && time.isAfter(services.now())) {
        message = 'Saved. You get a reminder on ${formatDate(time)}.';
      } else {
        message = 'Saved.';
      }
      if (mounted) Navigator.pop(context, message);
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not saved. Please try again.')),
      );
    }
  }

  Future<bool> _setReminder(Letter letter) async {
    try {
      return await widget.services.reminders.update(letter);
    } on Exception {
      return false; // The letter itself is saved.
    }
  }

  Future<void> _delete() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this letter?'),
        content: const Text('Its photo and reminder are deleted too.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await widget.services.reminders.cancel(widget.letter!);
    await widget.services.store.delete(widget.letter!);
    if (mounted) Navigator.pop(context, 'Deleted.');
  }

  Widget? _crop(int? row) => switch ((_photo, row)) {
    (final photo?, final row?) => PhotoCrop(
      photo: photo,
      box: widget.page!.lines[row].box,
    ),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final facts = widget.facts;
    final due = _due;
    final amount = _amount;
    final toCheck = [_dueChecked, _amountChecked].where((c) => !c).length;
    return AbsorbPointer(
      absorbing: _saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(facts == null ? 'Letter' : 'Check your letter'),
          actions: [
            if (widget.letter != null)
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: _delete,
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _PhotoPreview(path: _photoPath),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'For example: Electricity bill',
              ),
            ),
            const SizedBox(height: 16),
            FactCard(
              icon: Icons.event_rounded,
              title: 'Due date',
              value: due == null ? null : formatDate(due),
              detail: due == null ? null : formatWeekday(due),
              emptyText: facts == null
                  ? 'No due date'
                  : 'No due date found. Is there one in the letter?',
              warning: switch (_dueSource?.doubt) {
                DateDoubt.dayMonthOrder =>
                  'The day and month could be the other way round.',
                DateDoubt.yearMissing =>
                  'The letter gives no year, so this is the next such day.',
                _ => null,
              },
              crop: _crop(_dueSource?.row),
              checked: _dueChecked,
              onChecked: () => setState(() => _dueChecked = true),
              onChange: _pickDate,
              onClear: () => setState(() => _setDue(null)),
              alternatives: {
                for (final date
                    in (facts?.dates ?? const <FoundDate>[])
                        .where((d) => d.date != due)
                        .take(maxAlternatives))
                  formatDate(date.date): () => setState(() => _useDate(date)),
              },
            ),
            const SizedBox(height: 12),
            FactCard(
              icon: Icons.payments_rounded,
              title: 'Amount',
              value: amount == null ? null : formatAmount(amount, _currency),
              emptyText: facts == null
                  ? 'No amount'
                  : 'No amount found. Is there something to pay?',
              warning: _amountSource != null && _amountSource!.currency == null
                  ? 'No currency was read next to this number.'
                  : null,
              crop: _crop(_amountSource?.row),
              checked: _amountChecked,
              onChecked: () => setState(() => _amountChecked = true),
              onChange: _editAmount,
              onClear: () => setState(() {
                _amount = null;
                _amountSource = null;
                _amountChecked = true;
              }),
              alternatives: {
                for (final other
                    in (facts?.amounts ?? const <FoundAmount>[])
                        .where((a) => a.minorUnits != amount)
                        .take(maxAlternatives))
                  formatAmount(
                    other.minorUnits,
                    other.currency ?? defaultCurrency,
                  ): () =>
                      setState(() => _useAmount(other)),
              },
            ),
            const SizedBox(height: 12),
            _ReminderCard(
              due: due,
              choices: _reminderChoices,
              daysBefore: _remindDaysBefore,
              onChoose: (days) => setState(() => _remindDaysBefore = days),
            ),
            const SizedBox(height: 24),
          ],
        ),
        bottomNavigationBar: Material(
          color: theme.colorScheme.surface,
          shape: Border(
            top: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (toCheck > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      toCheck == 1
                          ? 'Compare 1 value with your letter first.'
                          : 'Compare $toCheck values with your letter first.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                FilledButton(
                  onPressed: toCheck == 0 && !_saving ? _save : null,
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.due,
    required this.choices,
    required this.daysBefore,
    required this.onChoose,
  });

  final DateTime? due;
  final List<int> choices;
  final int? daysBefore;
  final ValueChanged<int?> onChoose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final time = switch ((due, daysBefore)) {
      (final due?, final days?) => reminderTimeFor(due, days),
      _ => null,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(
                    time == null
                        ? Icons.notifications_off_rounded
                        : Icons.notifications_active_rounded,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Remind me', style: theme.textTheme.titleMedium),
                      Text(
                        due == null
                            ? 'Add a due date to get a reminder.'
                            : time == null
                            ? 'You get no reminder.'
                            : '${formatWeekday(time)}, ${formatDate(time)}, '
                                  '${formatTime(time)}',
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (due != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final days in choices)
                    ChoiceChip(
                      label: Text(reminderChoiceText(days)),
                      selected: daysBefore == days,
                      onSelected: (_) => onChoose(days),
                    ),
                  ChoiceChip(
                    label: const Text('No reminder'),
                    selected: daysBefore == null,
                    onSelected: (_) => onChoose(null),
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

/// The first row that reads like a name: often the sender.
String _suggestTitle(List<TextLine> rows) {
  for (final row in rows) {
    final text = row.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final letters = RegExp(r'\p{L}', unicode: true).allMatches(text).length;
    if (letters >= 4 && letters > text.length * 0.6 && text.length <= 60) {
      return text;
    }
  }
  return '';
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Show the whole letter',
    child: Material(
      clipBehavior: Clip.antiAlias,
      borderRadius: cardRadius,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => PhotoScreen(path: path)),
        ),
        child: SizedBox(
          height: 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                File(path),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                cacheWidth: 1080,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) =>
                    const Center(child: Text('The photo is missing')),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
                  decoration: const ShapeDecoration(
                    color: brandDeepTeal,
                    shape: StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.zoom_in_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      ExcludeSemantics(
                        child: Text(
                          'See all',
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge!.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
