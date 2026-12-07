import 'package:carnet/core/network/api_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _err(DioExceptionType type) => DioException(
      requestOptions: RequestOptions(path: '/v1/categories'),
      type: type,
    );

void main() {
  group('isConnectivityFailure — when the app may say "You\'re offline"', () {
    test('no connection at all → offline', () {
      expect(
        isConnectivityFailure(mapError(_err(DioExceptionType.connectionError))),
        isTrue,
      );
    });

    test('could not even connect (connect timeout) → offline', () {
      expect(
        isConnectivityFailure(
          mapError(_err(DioExceptionType.connectionTimeout)),
        ),
        isTrue,
      );
    });

    test('connected but the server was slow (receive timeout) → NOT offline',
        () {
      final f = mapError(_err(DioExceptionType.receiveTimeout));
      expect(f, isA<TimeoutFailure>());
      expect(isConnectivityFailure(f), isFalse);
    });

    test('send timeout (slow upload) → NOT offline', () {
      expect(
        isConnectivityFailure(mapError(_err(DioExceptionType.sendTimeout))),
        isFalse,
      );
    });

    test('server error → NOT offline', () {
      final e = DioException(
        requestOptions: RequestOptions(path: '/v1/x'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/v1/x'),
          statusCode: 503,
        ),
      );
      expect(isConnectivityFailure(mapError(e)), isFalse);
    });
  });
}
