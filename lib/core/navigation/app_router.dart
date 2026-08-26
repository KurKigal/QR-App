import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/qr_payload.dart';
import '../localization/app_localizations.dart';
import '../../data/models/scan_result.dart';
import '../../features/gallery/gallery_scan_screen.dart';
import '../../features/generator/generator_screen.dart';
import '../../features/generator/qr_preview_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/result/result_screen.dart';
import '../../features/scanner/scanner_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/scanner',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ScannerScreen(),
    ),
    GoRoute(
      path: '/gallery',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const GalleryScanScreen(),
    ),
    GoRoute(
      path: '/generator',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const GeneratorScreen(),
    ),
    GoRoute(
      path: '/qr-preview',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra;
        if (extra is QrPayload) {
          return QrPreviewScreen(payload: extra);
        }
        return const _MissingDataScreen();
      },
    ),
    GoRoute(
      path: '/result',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra;
        if (extra is ScanResult) {
          return ResultScreen(result: extra);
        }
        return const _MissingDataScreen();
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppShell(
        navigationShell: navigationShell,
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class _MissingDataScreen extends StatelessWidget {
  const _MissingDataScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => context.go('/'),
          child: Text(context.l10n.backHome),
        ),
      ),
    );
  }
}
