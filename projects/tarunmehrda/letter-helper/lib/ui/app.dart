import 'package:flutter/material.dart';

import '../services.dart';
import 'home_screen.dart';
import 'splash_screen.dart';
import 'theme.dart';

class LetterHelperApp extends StatelessWidget {
  const LetterHelperApp({super.key, required this.openServices});

  final Future<Services> Function() openServices;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Letter Helper',
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    home: _Start(openServices: openServices),
  );
}

class _Start extends StatefulWidget {
  const _Start({required this.openServices});

  final Future<Services> Function() openServices;

  @override
  State<_Start> createState() => _StartState();
}

class _StartState extends State<_Start> {
  late final _services = widget.openServices();
  var _splashDone = false;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _services,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Your letters could not be opened.\n\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }
      final services = snapshot.data;
      if (services == null || !_splashDone) {
        return SplashScreen(onDone: () => setState(() => _splashDone = true));
      }
      return HomeScreen(services: services);
    },
  );
}
