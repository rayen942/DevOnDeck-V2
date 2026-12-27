import 'package:flutter/material.dart';

import 'app.dart';
import 'app_dependencies.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(DevOnDeckApp(deps: AppDependencies.create()));
}
