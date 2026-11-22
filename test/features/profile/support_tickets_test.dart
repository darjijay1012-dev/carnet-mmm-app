import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:carnet/core/network/api_failure.dart';
import 'package:carnet/features/auth/presentation/providers/auth_provider.dart';
import 'package:carnet/features/profile/data/support_repository.dart';
import 'package:carnet/features/profile/presentation/providers/support_provider.dart';

/// Stands in for the API: remembers what was created and serves it back, so a
/// test can tell whether the list was reloaded after a ticket was raised.
class FakeSupportRepository implements SupportRepository {
  final List<SupportTicketSummary> _server;
  int listCalls = 0;
  Failure? createFails;

  FakeSupportRepository([List<SupportTicketSummary>? seed])
      : _server = [...?seed];

  @override
  Future<Either<Failure, SupportTicket>> createTicket(
    SupportTicketDraft draft,
  ) async {
    if (createFails != null) return Left(createFails!);
    _server.insert(
      0,
      SupportTicketSummary(
        id: 'tk_${_server.length + 1}',
        subject: draft.subject,
        category: draft.category,
        status: TicketStatus.open,
        createdAt: DateTime.now(),
      ),
    );
    return Right(
      SupportTicket(id: _server.first.id, subject: draft.subject, status: 'open'),
    );
  }

  @override
  Future<Either<Failure, List<SupportTicketSummary>>> listTickets() async {
    listCalls++;
    return Right(List.of(_server));
  }

  @override
  Future<Either<Failure, SupportTicketDetail>> getTicket(String id) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, SupportTicketMessage>> reply(
    String id,
    String message,
  ) async =>
      throw UnimplementedError();
}

void main() {
  late FakeSupportRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakeSupportRepository();
    container = ProviderContainer(
      overrides: [
        supportRepositoryProvider.overrideWithValue(repo),
        // Tickets are per-account and only load for a signed-in user.
        sessionUserIdProvider.overrideWithValue('user_1'),
      ],
    );
    addTearDown(container.dispose);
  });

  test('a ticket raised from Help shows up in the list straight away', () async {
    // The unread badge on Profile keeps this provider alive for the session,
    // which is what used to leave My Tickets showing a pre-ticket list.
    final sub = container.listen(supportTicketsProvider, (_, _) {});
    addTearDown(sub.close);
    expect(await container.read(supportTicketsProvider.future), isEmpty);

    final failure = await container
        .read(supportTicketsProvider.notifier)
        .create(const SupportTicketDraft(
          subject: 'Parcel never arrived',
          message: 'Ordered last week, nothing yet.',
        ));

    expect(failure, isNull);
    final rows = await container.read(supportTicketsProvider.future);
    expect(rows.map((t) => t.subject), ['Parcel never arrived']);
    expect(repo.listCalls, 2, reason: 'the list must be reloaded after create');
  });

  test('a failed create reports the message and leaves the list alone', () async {
    repo.createFails = const NetworkFailure('Could not reach the server');
    final sub = container.listen(supportTicketsProvider, (_, _) {});
    addTearDown(sub.close);
    await container.read(supportTicketsProvider.future);

    final failure = await container
        .read(supportTicketsProvider.notifier)
        .create(const SupportTicketDraft(subject: 'Hi', message: 'There'));

    expect(failure, 'Could not reach the server');
    expect(repo.listCalls, 1, reason: 'nothing was created, nothing to reload');
  });
}
