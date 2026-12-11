import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_l10n.dart';
import 'router.dart';
import 'session.dart';
import 'theme.dart';

class KhoyaPayaApp extends ConsumerStatefulWidget {
  const KhoyaPayaApp({super.key});

  @override
  ConsumerState<KhoyaPayaApp> createState() => _KhoyaPayaAppState();
}

class _KhoyaPayaAppState extends ConsumerState<KhoyaPayaApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(sessionProvider.notifier).restore(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(sessionProvider.notifier).restore();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppL10n.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(sessionProvider.select((s) => s.language)).locale,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
