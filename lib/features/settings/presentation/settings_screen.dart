import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/action_launcher_service.dart';
import '../data/settings_repository.dart';

/// App preferences screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static final Uri _supportEmailUri = Uri(
    scheme: 'mailto',
    path: 'contact.appsinfo@gmail.com',
    queryParameters: {'subject': 'QR Scanner App Support'},
  );

  static final Uri _privacyPolicyUri = Uri.parse(
    'https://docs.google.com/document/d/1uWuhDfsYWRybpyF9WknCJAfoGIKCCr5rKCtDIpPWXoY',
  );

  static final Uri _playStoreUri = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.lumencode.qrscanner',
  );

  Future<void> _confirmReset(
    BuildContext context,
    SettingsRepository repo,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset settings?'),
        content: const Text(
          'All scanner and appearance preferences will be restored to defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await repo.resetToDefaults();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Settings reset to defaults')),
        );
    }
  }

  Future<void> _toggleAutoOpenLinks(
    BuildContext context,
    SettingsRepository repo,
    bool enable,
  ) async {
    if (!enable) {
      await repo.setAutoOpenLinks(false);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Auto-open links?'),
        content: const Text(
          'Scanned web and app links will open immediately without showing '
          'the URL preview first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enable'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await repo.setAutoOpenLinks(true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settingsAsync = ref.watch(settingsStreamProvider);
    final settings = settingsAsync.value ?? const AppSettings();
    final repo = ref.read(settingsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: 'Menu',
            onSelected: (value) {
              if (value == 'reset') {
                _confirmReset(context, repo);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded, size: 20),
                    SizedBox(width: 12),
                    Text('Reset settings'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 16,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _SectionHeader(title: 'Scanner'),
                    CheckboxListTile(
                      secondary: const Icon(Icons.vibration_rounded),
                      title: const Text('Vibrate on scan'),
                      value: settings.vibrateOnScan,
                      onChanged: (val) => repo.setVibrateOnScan(val ?? false),
                    ),
                    CheckboxListTile(
                      secondary: const Icon(Icons.content_copy_rounded),
                      title: const Text('Auto-copy'),
                      value: settings.autoCopy,
                      onChanged: (val) => repo.setAutoCopy(val ?? false),
                    ),
                    CheckboxListTile(
                      secondary: const Icon(Icons.open_in_new_rounded),
                      title: const Text('Auto-open links'),
                      value: settings.autoOpenLinks,
                      onChanged: (val) => _toggleAutoOpenLinks(
                        context,
                        repo,
                        val ?? false,
                      ),
                    ),
                    CheckboxListTile(
                      secondary: const Icon(Icons.history_rounded),
                      title: const Text('Save history'),
                      value: settings.saveHistory,
                      onChanged: (val) => repo.setSaveHistory(val ?? false),
                    ),
                    const SizedBox(height: 16),
                    const _SectionHeader(title: 'Appearance'),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_outlined),
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined),
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            repo.setThemeMode(selection.first);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _SectionHeader(title: 'About'),
                    ListTile(
                      leading: const Icon(Icons.share_outlined),
                      title: const Text('Share App'),
                      onTap: () => SharePlus.instance.share(
                        ShareParams(
                          text:
                              'Check out QR Scanner:\n$_playStoreUri',
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.star_outline_rounded),
                      title: const Text('Rate Us'),
                      onTap: () => ActionLauncherService.launchExternalUri(
                        context,
                        _playStoreUri,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.help_outline_rounded),
                      title: const Text('Help & Support'),
                      onTap: () => ActionLauncherService.launchExternalUri(
                        context,
                        _supportEmailUri,
                        errorMessage: 'No email app found.',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy Policy'),
                      onTap: () => ActionLauncherService.launchExternalUri(
                        context,
                        _privacyPolicyUri,
                      ),
                    ),
                    const Spacer(),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'QR Scanner',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Version 1.0.0',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
