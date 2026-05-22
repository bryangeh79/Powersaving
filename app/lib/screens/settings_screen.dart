import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/location_provider.dart';
import '../widgets/app_card.dart';
import '../widgets/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final email = auth.currentUser?['email']?.toString() ?? 'â€”';

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor:
                      AppColors.primary.withValues(alpha: 0.15),
                  child: const Icon(Icons.person,
                      color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(email,
                          style:
                              Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text('Signed in',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _section('Account', [
            _tile(
              icon: Icons.workspace_premium_outlined,
              title: 'Subscription',
              onTap: () => Navigator.pushNamed(context, '/subscription'),
            ),
            _tile(
              icon: Icons.payment_outlined,
              title: 'Pricing & plans',
              onTap: () => Navigator.pushNamed(context, '/pricing'),
            ),
            _tile(
              icon: Icons.phone_android,
              title: 'Devices',
              onTap: () => Navigator.pushNamed(context, '/devices'),
            ),
            _tile(
              icon: Icons.link,
              title: 'Pairs',
              onTap: () => Navigator.pushNamed(context, '/pair'),
            ),
          ]),
          const SizedBox(height: 16),
          _section('Tracking', [
            Consumer<LocationProvider>(
              builder: (_, location, __) => SwitchListTile.adaptive(
                value: location.isTracking,
                onChanged: (v) {
                  if (v) {
                    location.startTracking();
                  } else {
                    location.stopTracking();
                  }
                },
                title: const Text('Background tracking'),
                subtitle: Text(
                  location.isTracking ? 'On' : 'Off',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _section('About', [
            _tile(
              icon: Icons.info_outline,
              title: 'Version',
              trailing: const Text('1.0.0'),
            ),
            _tile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy policy',
              onTap: () {},
            ),
          ]),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Log out?'),
                  content: const Text('You can sign in again any time.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.error),
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                await context.read<AuthProvider>().logout();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/login', (_) => false);
                }
              }
            },
            icon: const Icon(Icons.logout, color: AppColors.error),
            label: const Text('Log out',
                style: TextStyle(color: AppColors.error)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.error),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      trailing: trailing ??
          (onTap == null
              ? null
              : const Icon(Icons.chevron_right,
                  color: AppColors.textSecondary)),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

