import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'providers/settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const ModifiApp(),
    ),
  );
}

class ModifiApp extends ConsumerWidget {
  const ModifiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeVal = ref.watch(themeModeProvider);
    final themeMode = themeModeVal == 1 ? ThemeMode.light : (themeModeVal == 2 ? ThemeMode.dark : ThemeMode.system);

    return MaterialApp.router(
      title: 'Modifi',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
