import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/theme/theme_cubit.dart';

/// SettingsPage provides user preferences for the app. Currently it
/// exposes a Theme selector (Light / Dark / System) via a popup menu.
/// This page is intentionally simple and can be extended with more
/// settings (notifications, account, privacy, etc.).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          ListTile(
            title: const Text('Theme'),
            subtitle: const Text('Switch between Light and Dark mode'),
            trailing: BlocBuilder<ThemeCubit, ThemeMode>(builder: (context, mode) {
              return PopupMenuButton<ThemeMode>(
                onSelected: (m) {
                  if (m == ThemeMode.light) context.read<ThemeCubit>().setLight();
                  if (m == ThemeMode.dark) context.read<ThemeCubit>().setDark();
                  if (m == ThemeMode.system) context.read<ThemeCubit>().setSystem();
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
                  const PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                  const PopupMenuItem(value: ThemeMode.system, child: Text('System')),
                ],
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(mode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode),
                  const SizedBox(width: 8),
                  Text(mode == ThemeMode.dark ? 'Dark' : mode == ThemeMode.light ? 'Light' : 'System'),
                ]),
              );
            }),
          ),
        ]),
      ),
    );
  }
}
