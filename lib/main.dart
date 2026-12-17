import 'package:flutter/material.dart';

import 'app.dart';
import 'data/task_repository.dart';
import 'data/user_repository.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // لایه‌های داده و وضعیت مرکزی.
  final state = AppState(
    taskRepository: TaskRepository(),
    userRepository: UserRepository(),
  );
  await state.init();

  runApp(HamrahApp(state: state));
}
