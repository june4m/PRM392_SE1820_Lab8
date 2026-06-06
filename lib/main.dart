import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/injection.dart';
import 'presentation/app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Build the dependency graph (composition root) once at startup.
  final prefs = await SharedPreferences.getInstance();
  final dependencies = Dependencies.create(
    client: http.Client(),
    prefs: prefs,
  );

  runApp(EcommerceApp(dependencies: dependencies));
}
