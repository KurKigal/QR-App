import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/ads/ad_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const QrToolkitApp(),
    ),
  );

  // Start UMP + Mobile Ads after Flutter has rendered its first frame. Keeping
  // this outside QrToolkitApp also prevents widget tests from touching native
  // ad channels unless a test explicitly opts in.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    container.read(adServiceProvider.notifier).initialize();
  });
}
