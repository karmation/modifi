import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final saveToFolder = ref.watch(saveLocationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Appearance', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          ),
          ListTile(
            title: const Text('Theme'),
            subtitle: Text(themeMode == 0 ? 'System Default' : (themeMode == 1 ? 'Light' : 'Dark')),
            trailing: const Icon(Icons.palette),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Select Theme'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioListTile<int>(
                        title: const Text('System Default'),
                        value: 0,
                        groupValue: themeMode,
                        onChanged: (v) { ref.read(themeModeProvider.notifier).setTheme(v!); Navigator.pop(ctx); },
                      ),
                      RadioListTile<int>(
                        title: const Text('Light'),
                        value: 1,
                        groupValue: themeMode,
                        onChanged: (v) { ref.read(themeModeProvider.notifier).setTheme(v!); Navigator.pop(ctx); },
                      ),
                      RadioListTile<int>(
                        title: const Text('Dark'),
                        value: 2,
                        groupValue: themeMode,
                        onChanged: (v) { ref.read(themeModeProvider.notifier).setTheme(v!); Navigator.pop(ctx); },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('File Management', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          ),
          SwitchListTile(
            title: const Text('Save to Modifi folder by default'),
            subtitle: const Text('If disabled, the app will ask where to save each time (simulated)'),
            value: saveToFolder,
            onChanged: (v) => ref.read(saveLocationProvider.notifier).setLocation(v),
          ),
          ListTile(
            title: const Text('Clear cache / temp files'),
            subtitle: const Text('Free up space used by temporary processing files'),
            trailing: const Icon(Icons.delete_outline),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Temporary files cleared (simulation).')),
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('About', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.shield),
            onTap: () => context.push('/settings/privacy'),
          ),
          const ListTile(
            title: Text('Version'),
            subtitle: Text('1.0.0 (Build 1)'),
          ),
        ],
      ),
    );
  }
}
