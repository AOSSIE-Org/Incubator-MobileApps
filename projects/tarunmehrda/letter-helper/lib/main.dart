import 'package:flutter/material.dart';

import 'services.dart';
import 'ui/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LetterHelperApp(openServices: Services.open));
}
