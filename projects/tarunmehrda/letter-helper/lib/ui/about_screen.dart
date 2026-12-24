import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import 'envelope.dart';
import 'theme.dart';

const aossieLinks = {
  'Website': 'https://aossie.org/',
  'Discord': 'https://discord.gg/hjUhu33uAn',
  'X': 'https://x.com/aossie_org',
  'LinkedIn': 'https://www.linkedin.com/company/aossie/',
  'YouTube': 'https://www.youtube.com/@AOSSIE-Org',
  'Telegram': 'https://t.me/+bMWGzaMTMa8xN2Ex',
};

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(BuildContext context, String link) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(
      Uri.parse(link),
      mode: LaunchMode.externalApplication,
    ).onError((_, _) => false);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text('Open $link')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        titleTextStyle: theme.textTheme.titleLarge!.copyWith(
          color: Colors.white,
        ),
        backgroundColor: brandTeal,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          EnvelopePanel(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: Column(
                children: [
                  SvgPicture.asset('brand/logo.svg', height: 96),
                  const SizedBox(height: 8),
                  Text(
                    'Letter Helper',
                    style: theme.textTheme.titleLarge!.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _Promise(
              icon: Icons.lock_rounded,
              title: 'Your letters stay private',
              text:
                  'Letter Helper reads your letters on this phone. It has no '
                  'account, no ads and no permission to use the internet, so '
                  'your letters cannot be sent anywhere.',
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _Promise(
              icon: Icons.fact_check_rounded,
              title: 'Always check',
              text:
                  'Reading a photo can go wrong. Compare every date and amount '
                  'with your letter before you rely on it.',
            ),
          ),
          const SizedBox(height: 32),
          SvgPicture.asset(
            'brand/aossie-logo.svg',
            height: 96,
            semanticsLabel: 'AOSSIE',
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final MapEntry(key: name, value: link)
                    in aossieLinks.entries)
                  ActionChip(
                    label: Text(name),
                    onPressed: () => _open(context, link),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'Letter Helper',
              ),
              child: const Text('Open-source licences'),
            ),
          ),
          SizedBox(height: 16 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}

class _Promise extends StatelessWidget {
  const _Promise({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: Icon(icon, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
