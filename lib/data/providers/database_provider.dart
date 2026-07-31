import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/database.dart';

/// The single shared database instance, closed when the provider is disposed.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
