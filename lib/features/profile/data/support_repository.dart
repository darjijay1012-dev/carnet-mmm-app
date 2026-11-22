import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';

/// A support ticket the customer is about to raise from Help & Support.
///
/// `category` is required by the backend (`support.validation.js` →
/// `createTicketSchema`). The Help form does not ask for one, so every ticket
/// raised from the app is filed as `other`; the subject carries the detail.
class SupportTicketDraft {
  final String subject;
  final String message;
  final String? orderId;
  final String category;

  const SupportTicketDraft({
    required this.subject,
    required this.message,
    this.orderId,
    this.category = 'other',
  });

  Map<String, dynamic> toJson() => {
    'subject': subject,
    'category': category,
    'message': message,
    if (orderId != null) 'orderId': orderId,
  };
}

class SupportTicket {
  final String id;
  final String subject;
  final String status;

  const SupportTicket({
    required this.id,
    required this.subject,
    required this.status,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> j) => SupportTicket(
    id: (j['id'] ?? j['_id']).toString(),
    subject: j['subject']?.toString() ?? '',
    status: j['status']?.toString() ?? 'open',
  );
}


/// Where a ticket is, in the customer's words.
enum TicketStatus { open, inProgress, resolved, closed }

extension TicketStatusX on TicketStatus {
  static TicketStatus parse(String? raw) => switch (raw) {
        'in_progress' => TicketStatus.inProgress,
        'resolved' => TicketStatus.resolved,
        'closed' => TicketStatus.closed,
        _ => TicketStatus.open,
      };

  String get label => switch (this) {
        TicketStatus.open => 'Open',
        TicketStatus.inProgress => 'In progress',
        TicketStatus.resolved => 'Resolved',
        TicketStatus.closed => 'Closed',
      };

  bool get isLive => this == TicketStatus.open || this == TicketStatus.inProgress;
}

/// One message in a ticket thread.
class SupportTicketMessage {
  final String id;
  final String message;
  final List<String> attachments;
  final DateTime? createdAt;

  /// `user`, `agent` or `system`. Drives which side of the thread it sits on.
  final String senderRole;

  const SupportTicketMessage({
    required this.id,
    required this.message,
    required this.senderRole,
    this.attachments = const [],
    this.createdAt,
  });

  bool get isFromSupport => senderRole == 'agent';
  bool get isSystem => senderRole == 'system';

  factory SupportTicketMessage.fromJson(Map<String, dynamic> j) =>
      SupportTicketMessage(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        message: j['message']?.toString() ?? '',
        senderRole: j['senderRole']?.toString() ?? 'user',
        attachments:
            (j['attachments'] as List?)?.map((e) => e.toString()).toList() ??
                const [],
        createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? '')?.toLocal(),
      );
}

/// A ticket as it appears in the customer's list.
class SupportTicketSummary {
  final String id;
  final String subject;
  final String category;
  final String? orderId;
  final TicketStatus status;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;

  /// When support last answered. Used to show the unread dot: a reply the
  /// customer has not opened yet.
  final DateTime? lastAgentReplyAt;

  const SupportTicketSummary({
    required this.id,
    required this.subject,
    required this.category,
    required this.status,
    this.orderId,
    this.lastMessageAt,
    this.createdAt,
    this.lastAgentReplyAt,
  });

  factory SupportTicketSummary.fromJson(Map<String, dynamic> j) =>
      SupportTicketSummary(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        subject: j['subject']?.toString() ?? '',
        category: j['category']?.toString() ?? 'other',
        orderId: j['orderId']?.toString(),
        status: TicketStatusX.parse(j['status']?.toString()),
        lastMessageAt: DateTime.tryParse(j['lastMessageAt']?.toString() ?? '')?.toLocal(),
        createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? '')?.toLocal(),
        lastAgentReplyAt:
            DateTime.tryParse(j['lastAgentReplyAt']?.toString() ?? '')?.toLocal(),
      );
}

/// A ticket with its full thread.
class SupportTicketDetail extends SupportTicketSummary {
  final List<SupportTicketMessage> thread;

  const SupportTicketDetail({
    required super.id,
    required super.subject,
    required super.category,
    required super.status,
    super.orderId,
    super.lastMessageAt,
    super.createdAt,
    super.lastAgentReplyAt,
    this.thread = const [],
  });

  factory SupportTicketDetail.fromJson(Map<String, dynamic> j) {
    final base = SupportTicketSummary.fromJson(j);
    return SupportTicketDetail(
      id: base.id,
      subject: base.subject,
      category: base.category,
      status: base.status,
      orderId: base.orderId,
      lastMessageAt: base.lastMessageAt,
      createdAt: base.createdAt,
      lastAgentReplyAt: base.lastAgentReplyAt,
      thread: (j['thread'] as List?)
              ?.map((e) =>
                  SupportTicketMessage.fromJson((e as Map).cast<String, dynamic>()))
              .toList() ??
          const [],
    );
  }
}

class SupportRepository {
  final Dio _dio;
  SupportRepository(this._dio);

  Future<Either<Failure, SupportTicket>> createTicket(
    SupportTicketDraft draft,
  ) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.supportTickets,
        data: draft.toJson(),
      );
      final data = resp.data is Map && (resp.data as Map).containsKey('data')
          ? (resp.data as Map)['data'] as Map<String, dynamic>
          : resp.data as Map<String, dynamic>;
      return Right(SupportTicket.fromJson(data));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, List<SupportTicketSummary>>> listTickets() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.supportTickets);
      final data = resp.data;
      final rows = data is Map
          ? (data['data'] as List?) ?? const []
          : (data as List? ?? const []);
      return Right(rows
          .map((e) =>
              SupportTicketSummary.fromJson((e as Map).cast<String, dynamic>()))
          .toList());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, SupportTicketDetail>> getTicket(String id) async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.supportTicket(id));
      final data = resp.data is Map && (resp.data as Map).containsKey('data')
          ? (resp.data as Map)['data'] as Map<String, dynamic>
          : resp.data as Map<String, dynamic>;
      return Right(SupportTicketDetail.fromJson(data));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, SupportTicketMessage>> reply(
    String id,
    String message,
  ) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.supportTicketMessages(id),
        data: {'message': message},
      );
      final data = resp.data is Map && (resp.data as Map).containsKey('data')
          ? (resp.data as Map)['data'] as Map<String, dynamic>
          : resp.data as Map<String, dynamic>;
      // The reply endpoint echoes the message without a senderRole; it is
      // always the customer's own.
      return Right(SupportTicketMessage.fromJson({...data, 'senderRole': 'user'}));
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return SupportRepository(ref.watch(dioProvider));
});
