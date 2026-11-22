import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/support_repository.dart';

/// The customer's own tickets, newest activity first.
class SupportTicketsNotifier extends AsyncNotifier<List<SupportTicketSummary>> {
  @override
  Future<List<SupportTicketSummary>> build() {
    // Per-account data: rebuilt on sign-out / account switch so the next
    // account never sees the previous one's tickets or unread badge.
    if (ref.watch(sessionUserIdProvider) == null) return Future.value(const []);
    return _load();
  }

  Future<List<SupportTicketSummary>> _load() async {
    final res = await ref.read(supportRepositoryProvider).listTickets();
    return res.fold((f) => throw f, (rows) => rows);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  /// Raises a ticket and reloads the list so it shows up straight away.
  ///
  /// The list is kept alive for the whole session by the unread-count badge on
  /// Profile, so creating a ticket elsewhere would otherwise leave My Tickets
  /// showing the stale list it loaded first.
  /// Returns null on success, or a message to show the customer on failure.
  Future<String?> create(SupportTicketDraft draft) async {
    final res = await ref.read(supportRepositoryProvider).createTicket(draft);
    final failure = res.fold<String?>((f) => f.message, (_) => null);
    if (failure != null) return failure;
    // The unread badge watches this list, so reloading it recomputes the
    // count; invalidating the badge from here would be a circular dependency.
    await refresh();
    return null;
  }
}

final supportTicketsProvider =
    AsyncNotifierProvider<SupportTicketsNotifier, List<SupportTicketSummary>>(
  SupportTicketsNotifier.new,
);

/// One ticket with its thread.
class SupportTicketNotifier
    extends FamilyAsyncNotifier<SupportTicketDetail, String> {
  @override
  Future<SupportTicketDetail> build(String id) => _load(id);

  Future<SupportTicketDetail> _load(String id) async {
    final res = await ref.read(supportRepositoryProvider).getTicket(id);
    return res.fold((f) => throw f, (d) => d);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(arg));
  }

  /// Posts a reply and reloads the thread so the new message is shown in the
  /// order the server stored it, rather than optimistically guessed.
  /// Returns null on success, or a message to show the customer on failure.
  Future<String?> send(String message) async {
    final res = await ref.read(supportRepositoryProvider).reply(arg, message);
    final failure = res.fold<String?>((f) => f.message, (_) => null);
    if (failure != null) return failure;

    await refresh();
    // Replying means the customer has seen whatever support last said.
    await SupportReadMarks.markSeen(arg);
    ref.invalidate(supportTicketsProvider);
    ref.invalidate(supportUnreadCountProvider);
    return null;
  }
}

final supportTicketProvider = AsyncNotifierProvider.family<
    SupportTicketNotifier, SupportTicketDetail, String>(
  SupportTicketNotifier.new,
);

/// Which agent replies the customer has already opened.
///
/// Stored on the device rather than the server: the support API has no
/// per-customer read state, and an unread dot is a local affordance — getting
/// it slightly wrong across devices is better than not showing it at all.
class SupportReadMarks {
  SupportReadMarks._();

  static String _key(String ticketId) => 'support_seen_$ticketId';

  static Future<void> markSeen(String ticketId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(ticketId),
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  static Future<DateTime?> seenAt(String ticketId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(ticketId));
    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// True when support has replied since the customer last opened the thread.
  static Future<bool> hasUnread(SupportTicketSummary t) async {
    final replied = t.lastAgentReplyAt;
    if (replied == null) return false;
    final seen = await seenAt(t.id);
    return seen == null || replied.isAfter(seen);
  }
}

/// How many tickets have an unopened reply — the dot on the Support row.
final supportUnreadCountProvider = FutureProvider<int>((ref) async {
  final tickets = await ref.watch(supportTicketsProvider.future);
  var n = 0;
  for (final t in tickets) {
    if (await SupportReadMarks.hasUnread(t)) n++;
  }
  return n;
});
