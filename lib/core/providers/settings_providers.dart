import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// User-selected theme mode, persisted for the session.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
