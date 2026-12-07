import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/widgets/auth_intercept_sheet.dart';

/// Opens a sign-in-only screen from a screen guests can see.
///
/// Use this, not a bare `context.push`, for any route in the router's
/// protected list (`_protectedPathPrefixes` in app_router.dart) when the
/// current screen is reachable by guests.
///
/// Why: for a guest, the router guard rewrites the pushed location to
/// `/home?authRequired=…`. As a *push*, that stacks a second copy of the Home
/// shell page on top of the first; go_router trips its page-registry
/// assertion, the duplicate is torn down again, and the customer sees the
/// screen wobble and never arrives. (The guard is still right for `go` and
/// deep links — it is only the push form that cannot be redirected.)
///
/// Here the guest gets the sign-in sheet in place, and the push happens only
/// once they are signed in, so the guard never has to step in. Repeated taps
/// while the sheet or a push is in progress are ignored.
extension ProtectedNavigation on BuildContext {
  static bool _inProgress = false;

  Future<void> pushSignedIn(
    String location, {
    String heading = 'Sign in to continue',
  }) async {
    if (_inProgress) return;
    _inProgress = true;
    try {
      // Read through the scope so any widget can call this — including ones
      // with no WidgetRef, like the home top bar's sliver delegate.
      if (ProviderScope.containerOf(this, listen: false).read(authProvider).isGuest) {
        final ok = await AuthInterceptSheet.show(this, heading: heading);
        if (!ok || !mounted) return;
      }
      if (!mounted) return;
      // Not awaited: the route's own lifetime is not part of this tap.
      push(location);
    } finally {
      _inProgress = false;
    }
  }
}
