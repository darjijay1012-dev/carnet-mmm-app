import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_strings.dart';
import 'core/notifications/push_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

class CarnetApp extends ConsumerStatefulWidget {
  const CarnetApp({super.key});

  @override
  ConsumerState<CarnetApp> createState() => _CarnetAppState();
}

class _CarnetAppState extends ConsumerState<CarnetApp> {
  @override
  void initState() {
    super.initState();
    // Best-effort FCM init. Disabled gracefully if Firebase isn't configured.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pushServiceProvider).init();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Register the device token on sign-in; drop it on sign-out.
    ref.listen<AuthState>(authProvider, (prev, next) {
      if (prev?.isAuthenticated != true && next.isAuthenticated) {
        ref.read(pushServiceProvider).syncToken();
      } else if (prev?.isAuthenticated == true && !next.isAuthenticated) {
        ref.read(pushServiceProvider).unregister();
      }
    });

    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
