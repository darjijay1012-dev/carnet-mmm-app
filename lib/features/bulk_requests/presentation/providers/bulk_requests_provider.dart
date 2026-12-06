import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/bulk_requests_repository.dart';
import '../../domain/bulk_request_draft.dart';
import '../../domain/bulk_request_models.dart';

/// The customer's bulk requests, newest first (the server's order).
class BulkRequestsNotifier extends AsyncNotifier<List<BulkRequest>> {
  @override
  Future<List<BulkRequest>> build() {
    // Per-account data: rebuilt on sign-out / account switch.
    if (ref.watch(sessionUserIdProvider) == null) return Future.value(const []);
    return _load();
  }

  Future<List<BulkRequest>> _load() async {
    final res = await ref.read(bulkRequestsRepositoryProvider).list();
    return res.fold((f) => throw f, (rows) => rows);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_load);
  }

  /// Swaps in a freshly loaded copy of one request, so the list matches the
  /// detail screen the customer just looked at (status, payment).
  void replace(BulkRequest fresh) {
    final rows = state.valueOrNull;
    if (rows == null) return;
    state = AsyncData([
      for (final r in rows) r.id == fresh.id ? fresh : r,
    ]);
  }

  /// Sends a request. On success the list is reloaded so it shows up in
  /// My bulk requests straight away.
  Future<BulkRequest> submit(BulkRequestDraft draft) async {
    final res = await ref.read(bulkRequestsRepositoryProvider).create(draft);
    final created = res.fold((f) => throw f, (r) => r);
    ref.invalidateSelf();
    return created;
  }
}

final bulkRequestsProvider =
    AsyncNotifierProvider<BulkRequestsNotifier, List<BulkRequest>>(
  BulkRequestsNotifier.new,
);

/// One request, loaded fresh each time its screen opens.
final bulkRequestDetailProvider =
    FutureProvider.autoDispose.family<BulkRequest, String>((ref, id) async {
  final res = await ref.watch(bulkRequestsRepositoryProvider).get(id);
  final fresh = res.fold((f) => throw f, (r) => r);
  // After the await, so this never modifies another provider mid-build.
  if (ref.exists(bulkRequestsProvider)) {
    ref.read(bulkRequestsProvider.notifier).replace(fresh);
  }
  return fresh;
});
