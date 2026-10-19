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
}

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return SupportRepository(ref.watch(dioProvider));
});
