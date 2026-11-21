import 'package:carnet/core/utils/phone.dart';
import 'package:flutter_test/flutter_test.dart';

/// Found during customer E2E: the bulk order form rejected a plain 10-digit
/// mobile number with "Enter E.164 phone".
void main() {
  test('TC-PH-01 plain 10-digit Indian mobile becomes +91', () {
    expect(toE164India('9876543210'), '+919876543210');
  });
  test('TC-PH-02 spaces and dashes are fine', () {
    expect(toE164India('98765 43210'), '+919876543210');
    expect(toE164India('98765-43210'), '+919876543210');
  });
  test('TC-PH-03 leading 0, 91 and +91 forms', () {
    expect(toE164India('09876543210'), '+919876543210');
    expect(toE164India('919876543210'), '+919876543210');
    expect(toE164India('+91 98765 43210'), '+919876543210');
  });
  test('TC-PH-04 other international numbers in + form pass through', () {
    expect(toE164India('+14155552671'), '+14155552671');
  });
  test('TC-PH-05 invalid input is rejected', () {
    for (final bad in ['', '   ', '12345', '5876543210', '98765432', 'abc', '+0123', '987654321012']) {
      expect(toE164India(bad), isNull, reason: bad);
    }
  });
}
