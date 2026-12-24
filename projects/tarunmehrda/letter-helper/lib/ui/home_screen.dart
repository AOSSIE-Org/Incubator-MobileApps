import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show HapticFeedback, SystemUiOverlayStyle;
import 'package:flutter_svg/flutter_svg.dart';

import '../data/letter.dart';
import '../facts/find_facts.dart';
import '../services.dart';
import 'about_screen.dart';
import 'envelope.dart';
import 'format.dart';
import 'home_header.dart';
import 'letter_card.dart';
import 'reading_view.dart';
import 'review_screen.dart';
import 'theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services});

  final Services services;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Letter>? _letters;

  /// The photo that is being read now.
  String? _reading;

  /// "Due in 3 days" must be right when the app is opened again days later.
  late final AppLifecycleListener _onResume;

  Services get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _onResume = AppLifecycleListener(onResume: () => setState(() {}));
    _reload();
    _scan(_services.photos.recoverPhoto);
  }

  @override
  void dispose() {
    _onResume.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final letters = await _services.store.all();
    if (mounted) setState(() => _letters = letters);
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _chooseSource() async {
    final photos = _services.photos;
    final source = await showModalBottomSheet<Future<String?> Function()>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lay the letter flat, in good light',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _SourceButton(
                    icon: Icons.photo_camera_rounded,
                    label: 'Take a photo',
                    filled: true,
                    onTap: () => Navigator.pop(context, photos.takePhoto),
                  ),
                  const SizedBox(width: 12),
                  _SourceButton(
                    icon: Icons.photo_library_rounded,
                    label: 'Choose a photo',
                    onTap: () => Navigator.pop(context, photos.choosePhoto),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (source != null) await _scan(source);
  }

  Future<void> _scan(Future<String?> Function() source) async {
    try {
      final photo = await source();
      if (photo == null || !mounted) return;
      setState(() => _reading = photo);
      final page = await _services.scanner.scan(photo);
      await _services.photos.discard(photo);
      final facts = findFacts([
        for (final line in page.lines) line.text,
      ], today: _services.now());
      if (!mounted) return;
      setState(() => _reading = null);
      await _open(ReviewScreen.scanned(_services, page: page, facts: facts));
    } on Exception {
      _say('This photo could not be read. Please try another one.');
    } finally {
      if (mounted && _reading != null) setState(() => _reading = null);
    }
  }

  Future<void> _open(ReviewScreen screen) async {
    final message = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => screen));
    await _reload();
    if (message != null) _say(message);
  }

  Future<void> _setDone(Letter letter, bool done) async {
    HapticFeedback.selectionClick().ignore();
    final changed = await _services.store.save(letter.withDone(done));
    await _reload();
    await _services.reminders.update(changed);
  }

  /// The letters in the order they need attention.
  List<Widget> _sections(List<Letter> letters) {
    final today = _services.now();
    final late = <Letter>[], next = <Letter>[], undated = <Letter>[];
    final done = <Letter>[];
    for (final letter in letters) {
      final list = switch (letter.due) {
        _ when letter.done => done,
        null => undated,
        final due when daysUntil(due, today) < 0 => late,
        _ => next,
      };
      list.add(letter);
    }
    for (final list in [late, next]) {
      list.sort((a, b) => a.due!.compareTo(b.due!));
    }
    return [
      for (final (title, list) in [
        ('Late', late),
        ('Coming up', next),
        ('Without a date', undated),
        ('Finished', done),
      ])
        if (list.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          for (final letter in list)
            Padding(
              key: ValueKey(letter.id),
              padding: const EdgeInsets.only(bottom: 10),
              child: LetterCard(
                letter: letter,
                today: today,
                onOpen: () => _open(ReviewScreen.saved(_services, letter)),
                onDone: (done) => _setDone(letter, done),
              ),
            ),
        ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final letters = _letters;
    final reading = _reading;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('Your letters'),
            titleTextStyle: Theme.of(
              context,
            ).textTheme.titleLarge!.copyWith(color: Colors.white),
            backgroundColor: brandTeal,
            surfaceTintColor: Colors.transparent,
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            titleSpacing: 24,
            actionsPadding: const EdgeInsets.only(right: 8),
            actions: [
              IconButton(
                tooltip: 'About',
                icon: const Icon(Icons.info_outline_rounded),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                ),
              ),
            ],
          ),
          if (reading != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: SizedBox(
                height: 480,
                child: ReadingView(photoPath: reading),
              ),
            )
          else if (letters == null)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (letters.isEmpty)
            const SliverToBoxAdapter(child: _Empty())
          else ...[
            SliverToBoxAdapter(
              child: HomeHeader(letters: letters, today: _services.now()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
              sliver: SliverList.list(children: _sections(letters)),
            ),
          ],
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: reading != null
          ? null
          : SizedBox(
              height: 60,
              child: FloatingActionButton.extended(
                onPressed: _chooseSource,
                icon: const Icon(Icons.document_scanner_rounded),
                label: const Text('Scan a letter'),
              ),
            ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = filled ? Colors.white : colors.onSurface;
    return Expanded(
      child: Material(
        color: filled ? brandTeal : colors.surfaceContainerHighest,
        borderRadius: cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 8),
            child: Column(
              children: [
                Icon(icon, size: 36, color: color),
                const SizedBox(height: 12),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium!.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  static const _steps = [
    (Icons.document_scanner_rounded, 'Scan', 'Photograph a bill or a letter.'),
    (Icons.fact_check_rounded, 'Check', 'Compare the date and the amount.'),
    (Icons.notifications_rounded, 'Relax', 'You get a reminder in time.'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        EnvelopePanel(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Column(
              children: [
                SvgPicture.asset('brand/letter-scene.svg', height: 176),
                const SizedBox(height: 20),
                Text(
                  'Never miss a due date',
                  style: theme.textTheme.headlineMedium!.copyWith(
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
          child: Column(
            children: [
              for (final (icon, title, text) in _steps)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: Icon(icon),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: theme.textTheme.titleMedium),
                            Text(text),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Your letters never leave this phone.',
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
