// Data Layer - Tag Provider

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/data/repositories/tag_repository.dart';
import 'package:habit_flow/presentation/widgets/stateful_tag_chip.dart';

final tagsProvider = FutureProvider<List<Tag>>((ref) async {
  final repo = ref.watch(tagRepositoryProvider);
  return await repo.getAllTags();
});

final addTagProvider = Provider<Tag>((ref, String name) async {
  final repo = ref.watch(tagRepositoryProvider);
  return await repo.insertTag(name);
});