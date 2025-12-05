import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:atten/features/admin/presentation/screens/splash_screen.dart';
import 'package:atten/core/theme/app_theme.dart';
import 'package:atten/routes/app_router.dart';

void main() {
  runApp(const ProviderScope(child: AttenApp()));
}

class AttenApp extends ConsumerWidget {
  const AttenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Atten - Attendance Made Easy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
