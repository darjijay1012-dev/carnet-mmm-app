import 'package:carnet/core/router/app_routes.dart';
import 'package:carnet/core/router/protected_navigation.dart';
import 'package:carnet/features/auth/presentation/providers/auth_provider.dart';
import 'package:carnet/features/auth/presentation/widgets/auth_intercept_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Regression: Home → "Enquire Now" (bulk order) used a bare push. For guests
/// the router guard rewrote it to a push of `/home?authRequired=…`, stacking
/// Home on itself: go_router assertion, the screen wobbled, nothing opened.

class _Auth extends AuthNotifier {
  _Auth(this._initial);
  final AuthState _initial;
  @override
  AuthState build() => _initial;
  void signIn() => state = const AuthState(status: AuthStatus.authenticated);
}

class _Home extends StatelessWidget {
  const _Home();
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => context.pushSignedIn(AppRoutes.bulkOrder),
            child: const Text('Enquire Now'),
          ),
        ),
      );
}

/// Same shape as the app router: Home inside a ShellRoute, bulk order outside
/// it, and the same guest guard.
GoRouter _router(ProviderContainer c) => GoRouter(
      initialLocation: AppRoutes.home,
      redirect: (_, s) {
        final loc = s.uri.toString();
        if (c.read(authProvider).isGuest && loc.startsWith(AppRoutes.bulkOrder)) {
          return '${AppRoutes.home}?authRequired=${Uri.encodeQueryComponent(loc)}';
        }
        return null;
      },
      routes: [
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            GoRoute(
              path: AppRoutes.home,
              pageBuilder: (_, _) => const NoTransitionPage(child: _Home()),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.bulkOrder,
          builder: (_, _) => const Scaffold(body: Text('BULK ORDER SCREEN')),
        ),
      ],
    );

Future<(ProviderContainer, GoRouter)> _pump(WidgetTester t, AuthStatus status) async {
  final c = ProviderContainer(
    overrides: [authProvider.overrideWith(() => _Auth(AuthState(status: status)))],
  );
  addTearDown(c.dispose);
  final r = _router(c);
  await t.pumpWidget(
    UncontrolledProviderScope(container: c, child: MaterialApp.router(routerConfig: r)),
  );
  return (c, r);
}

void main() {
  testWidgets('signed in: Enquire Now opens the bulk order screen', (t) async {
    final (_, r) = await _pump(t, AuthStatus.authenticated);
    await t.tap(find.text('Enquire Now'));
    await t.pumpAndSettle();
    expect(find.text('BULK ORDER SCREEN'), findsOneWidget);
    expect(r.routerDelegate.currentConfiguration.last.matchedLocation, AppRoutes.bulkOrder);
  });

  testWidgets('guest: sign-in sheet in place, no redirect push, then bulk order',
      (t) async {
    final (c, r) = await _pump(t, AuthStatus.guest);
    await t.tap(find.text('Enquire Now'));
    await t.pumpAndSettle();

    // The sheet is up over Home; the router never stacked a second Home.
    expect(find.byType(AuthInterceptSheet), findsOneWidget);
    expect(find.text('BULK ORDER SCREEN'), findsNothing);
    expect(r.routerDelegate.currentConfiguration.uri.toString(), AppRoutes.home);

    // Repeated taps while the sheet is open are ignored (no second sheet).
    // (The sheet covers the button, so tap through the helper directly.)
    final ctx = t.element(find.byType(_Home));
    // ignore: unawaited_futures
    ctx.pushSignedIn(AppRoutes.bulkOrder);
    await t.pump();
    expect(find.byType(AuthInterceptSheet), findsOneWidget);

    // Signing in closes the sheet with `true`, then the push goes through.
    (c.read(authProvider.notifier) as _Auth).signIn();
    Navigator.of(t.element(find.byType(AuthInterceptSheet))).pop(true);
    await t.pumpAndSettle();
    expect(find.text('BULK ORDER SCREEN'), findsOneWidget);
  });

  testWidgets('guest who dismisses the sheet stays on Home', (t) async {
    final (_, r) = await _pump(t, AuthStatus.guest);
    await t.tap(find.text('Enquire Now'));
    await t.pumpAndSettle();
    Navigator.of(t.element(find.byType(AuthInterceptSheet))).pop(false);
    await t.pumpAndSettle();
    expect(find.text('BULK ORDER SCREEN'), findsNothing);
    expect(find.byType(AuthInterceptSheet), findsNothing);
    expect(r.routerDelegate.currentConfiguration.uri.toString(), AppRoutes.home);
    expect(t.takeException(), isNull);
  });
}
