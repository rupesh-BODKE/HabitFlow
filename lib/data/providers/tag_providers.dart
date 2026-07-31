import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities.dart';
import '../../domain/use_cases.dart';
import '../repositories/tag_repository.dart';
import 'database_provider.dart';

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  return DriftTagRepository(ref.watch(databaseProvider));
});

/// The current list of tags, refreshed whenever a mutation happens.
final tagsProvider = FutureProvider<List<Tag>>((ref) {
  final repo = ref.watch(tagRepositoryProvider);
  return GetAllTags(repo).call();
});

/// Exposes tag mutations and invalidates [tagsProvider] after each one.
final tagControllerProvider = Provider<TagController>((ref) {
  return TagController(
    repository: ref.watch(tagRepositoryProvider),
    ref: ref,
  );
});

class TagController {
  final TagRepository repository;
  final Ref ref;

  TagController({required this.repository, required this.ref});

  Future<void> add(String name) async {
    await AddTagUseCase(repository).call(name);
    ref.invalidate(tagsProvider);
  }

  Future<void> rename(Tag tag, String newName) async {
    await RenameTagUseCase(repository).call(tag.id, newName);
    ref.invalidate(tagsProvider);
  }

  Future<void> delete(Tag tag) async {
    await DeleteTagUseCase(repository).call(tag.id);
    ref.invalidate(tagsProvider);
  }
}
