import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/models.dart';
import '../data/store.dart';

/// Gives every screen the database and the user's choices, and rebuilds them when a choice changes.
class AppScope extends InheritedNotifier<UserStore> {
  const AppScope({super.key, required this.db, required UserStore store, required super.child}) : super(notifier: store);

  final CodeDatabase db;
  UserStore get store => notifier!;

  /// The car the user picked, or null for "all cars".
  CarMake? get make => db.make(store.makeId);

  static AppScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!;
}
