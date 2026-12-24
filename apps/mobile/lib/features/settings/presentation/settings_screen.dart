import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/main.dart' show localeProvider, themeModeProvider;
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool notifications = true;
  bool marketing = false;

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final dark = ref.watch(themeModeProvider) == ThemeMode.dark;
    return VScaffold(
      title: 'Settings',
      children: [
        const VOverline('Preferences', icon: Icons.tune_outlined),
        const VSectionTitle('App experience'),
        VToggleTile(
          icon: Icons.notifications_none_outlined,
          title: 'Notifications',
          subtitle: 'Job updates, messages, and important account alerts.',
          value: notifications,
          onChanged: (value) => setState(() => notifications = value),
        ),
        const SizedBox(height: 12),
        VCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.language_outlined),
            title: const Text('Language'),
            subtitle: Text(locale.languageCode == 'ta' ? 'தமிழ்' : 'English'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => ref.read(localeProvider.notifier).toggle(),
          ),
        ),
        const SizedBox(height: 12),
        VToggleTile(
          icon: Icons.campaign_outlined,
          title: 'Marketing choices',
          subtitle: 'Choose whether VLink may send product updates.',
          value: marketing,
          onChanged: (value) => setState(() => marketing = value),
        ),
        const SizedBox(height: 12),
        VToggleTile(
          icon: Icons.dark_mode_outlined,
          title: 'Dark mode',
          subtitle: 'Use a darker surface for low-light environments.',
          value: dark,
          onChanged: (value) => ref.read(themeModeProvider.notifier).setDark(value),
        ),
        const VSectionTitle('Privacy and support'),
        _SettingsLink(icon: Icons.privacy_tip_outlined, title: 'Privacy and your data', onTap: () => context.push('/settings/privacy')),
        _SettingsLink(icon: Icons.policy_outlined, title: 'Cancellation and refund policies', onTap: () => context.push('/settings/policies')),
        _SettingsLink(icon: Icons.help_outline, title: 'Help and support', onTap: () => context.push('/settings/help')),
        _SettingsLink(icon: Icons.description_outlined, title: 'Terms, privacy policy and About', subtitle: 'VLink v1.0.0', onTap: () => context.push('/settings/legal')),
        const VSectionTitle('More'),
        _SettingsLink(icon: Icons.star_outline, title: 'Rate the app'),
        _SettingsLink(icon: Icons.share_outlined, title: 'Share VLink'),
      ],
    );
  }
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({required this.icon, required this.title, this.subtitle, this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: VCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle!),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
