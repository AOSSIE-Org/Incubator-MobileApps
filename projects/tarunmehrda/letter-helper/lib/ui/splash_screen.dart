import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../config.dart';
import 'envelope.dart';
import 'theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final _timer = Timer(splashDuration, widget.onDone);

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: brandTeal,
    body: Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset('brand/logo.svg', width: 128),
                const SizedBox(height: 16),
                Text(
                  'Letter Helper',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium!.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        ClipPath(
          clipper: const FlapClipper(),
          child: Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.only(top: FlapClipper.depth + 24),
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 32),
              child: SvgPicture.asset(
                'brand/aossie-logo.svg',
                height: 88,
                semanticsLabel: 'AOSSIE',
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
