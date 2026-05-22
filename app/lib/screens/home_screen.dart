import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/location_provider.dart';
import '../providers/pair_provider.dart';
import '../providers/subscription_provider.dart';
import '../widgets/app_card.dart';
import '../widgets/app_colors.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationProvider>().fetchCurrentLocation();
      context.read<PairProvider>().listPairs();
      context.read<SubscriptionProvider>().fetchSubscription();
    });
  }

  @override
  Widget build(BuildContext context) {
    final location = context.watch<LocationProvider>();
    final pair = context.watch<PairProvider>();
    final sub = context.watch<SubscriptionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PowerSaving'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<LocationProvider>().fetchCurrentLocation();
          await context.read<PairProvider>().listPairs();
          await context.read<SubscriptionProvider>().fetchSubscription();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _trackingCard(context, location),
            const SizedBox(height: 12),
            _quickActions(context),
            const SizedBox(height: 12),
            _pairsCard(context, pair),
            const SizedBox(height: 12),
            _subscriptionCard(context, sub),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _trackingCard(BuildContext context, LocationProvider location) {
    final pos = location.currentPosition;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tracking',
                  style: Theme.of(context).textTheme.titleLarge),
              StatusBadge(
                online: location.isTracking,
                labelOnline: 'Active',
                labelOffline: 'Idle',
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (pos != null) ...[
            _statRow(Icons.my_location, 'Latitude',
                pos.latitude.toStringAsFixed(6)),
            const SizedBox(height: 6),
            _statRow(Icons.explore_outlined, 'Longitude',
                pos.longitude.toStringAsFixed(6)),
            const SizedBox(height: 6),
            _statRow(Icons.gps_fixed, 'Accuracy',
                '${pos.accuracy.toStringAsFixed(1)} m'),
            if (pos.speed >= 0) ...[
              const SizedBox(height: 6),
              _statRow(Icons.speed_outlined, 'Speed',
                  '${(pos.speed * 3.6).toStringAsFixed(1)} km/h'),
            ],
          ] else ...[
            Text(
              location.error ?? 'No location yet â€” tap Start to begin.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: location.isTracking ? 'Stop' : 'Start',
                  icon: location.isTracking
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outline,
                  onPressed: () {
                    if (location.isTracking) {
                      location.stopTracking();
                    } else {
                      location.startTracking();
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _actionTile(
            context,
            icon: Icons.link,
            label: 'Pairs',
            onTap: () => Navigator.pushNamed(context, '/pair'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionTile(
            context,
            icon: Icons.phone_android,
            label: 'Devices',
            onTap: () => Navigator.pushNamed(context, '/devices'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionTile(
            context,
            icon: Icons.workspace_premium_outlined,
            label: 'Plan',
            onTap: () => Navigator.pushNamed(context, '/subscription'),
          ),
        ),
      ],
    );
  }

  Widget _actionTile(BuildContext context,
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(height: 8),
          Text(label,
              style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _pairsCard(BuildContext context, PairProvider pair) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Paired devices',
                  style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/pair'),
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (pair.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (pair.pairs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No pairs yet. Create or join one to share location.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...pair.pairs.take(3).map((p) {
              final device =
                  (p['pairedDevice'] as Map?) ?? const <String, dynamic>{};
              final name = device['name'] ?? device['model'] ?? 'Device';
              final online = device['isActive'] == true;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.phone_iphone,
                        color: AppColors.textSecondary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(name.toString())),
                    StatusBadge(online: online),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _subscriptionCard(BuildContext context, SubscriptionProvider sub) {
    final data = sub.subscription ?? const <String, dynamic>{};
    final plan = data['plan'] ?? data['status'] ?? 'Free';
    final limit = data['devicePairLimit'] ?? 1;

    return AppCard(
      onTap: () => Navigator.pushNamed(context, '/subscription'),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.workspace_premium_outlined,
                color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Plan: ${plan.toString().toUpperCase()}',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '$limit device pair${limit == 1 ? '' : 's'}',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  Widget _statRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: AppColors.textSecondary)),
        const Spacer(),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

