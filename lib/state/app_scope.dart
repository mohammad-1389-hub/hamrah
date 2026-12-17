import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// دسترسی آسان به [AppState] در درخت ویجت‌ها.
/// هر ویجتی که `AppScope.of(context)` را صدا بزند با تغییر وضعیت بازسازی می‌شود.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope در بالای درخت ویجت‌ها پیدا نشد.');
    return scope!.notifier!;
  }
}
