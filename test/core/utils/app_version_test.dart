import 'package:flutter_test/flutter_test.dart';

import 'package:carnet/core/utils/app_version.dart';

void main() {
  group('isVersionBelow (force-update gate)', () {
    test('older patch / minor / major is below', () {
      expect(isVersionBelow('1.0.3', '1.0.4'), isTrue);
      expect(isVersionBelow('1.0.9', '1.1.0'), isTrue);
      expect(isVersionBelow('1.9.9', '2.0.0'), isTrue);
    });

    test('equal or newer is not below (current build never locked out)', () {
      expect(isVersionBelow('1.0.4', '1.0.4'), isFalse);
      expect(isVersionBelow('1.0.5', '1.0.4'), isFalse);
      expect(isVersionBelow('1.10.0', '1.9.0'), isFalse);
    });

    test('ignores build suffix and pads missing parts', () {
      expect(isVersionBelow('1.0.4+9', '1.0.4'), isFalse);
      expect(isVersionBelow('1.0', '1.0.0'), isFalse);
      expect(isVersionBelow('1.0', '1.0.1'), isTrue);
    });

    test('unparseable versions never block', () {
      expect(isVersionBelow('', '1.0.0'), isFalse);
      expect(isVersionBelow('1.0.x', '9.0.0'), isFalse);
      expect(isVersionBelow('1.0.0', 'latest'), isFalse);
    });
  });
}
