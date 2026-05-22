import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/subscription_provider.dart';
import '../widgets/app_card.dart';
import '../widgets/app_colors.dart';
import '../widgets/primary_button.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionProvider>().fetchSubscription();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();
    final data = sub.subscription;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: RefreshIndicator(
        onRefresh: () => context.read<SubscriptionProvider>().fetchSubscription(),
        child: sub.isLoading && data == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _planCard(context, data),
                  const SizedBox(height: 16),
                  _detailsCard(context, data),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'See plans',
                    icon: Icons.upgrade,
                    onPressed: () =>
                        Navigator.pushNamed(context, '/pricing'),
                  ),
                  if (sub.error != null) ...[
                    const SizedBox(height: 12),
                    AppCard(
                      color: AppColors.error.withValues(alpha: 0.08),
                      child: Text(sub.error!,
                          style: const TextStyle(color: AppColors.error)),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _planCard(BuildContext context, Map<String, dynamic>? data) {
    final plan =
        (data?['plan'] ?? data?['status'] ?? 'Free').toString().toUpperCase();
    final isPaid = plan != 'FREE' && plan != 'CANCELED';
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    Text('Current plan',
                        style:
                            TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 2),
                    Text(plan,
                        style:
                            Theme.of(context).textTheme.headlineMedium),
                  ],
                ),
              ),
              if (isPaid)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Active',
                      style: TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailsCard(BuildContext context, Map<String, dynamic>? data) {
    final limit = data?['devicePairLimit'] ?? 1;
    final base = data?['baseDevicePairs'] ?? limit;
    final extra = data?['extraDevicePairs'] ?? 0;
    final periodEnd = data?['currentPeriodEnd']?.toString() ??
        data?['periodEnd']?.toString();
    final history = data?['historyDays'] ?? 30;

    return AppCard(
      child: Column(
        children: [
          _row(Icons.devices, 'Device pair limit', '$limit'),
          const Divider(height: 20),
          _row(Icons.add_to_queue, 'Base pairs', '$base'),
          const Divider(height: 20),
          _row(Icons.upgrade, 'Extra pairs', '$extra'),
          const Divider(height: 20),
          _row(Icons.history, 'History retention', '$history days'),
          if (periodEnd != null) ...[
            const Divider(height: 20),
            _row(Icons.event, 'Renews', periodEnd),
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: TextStyle(color: AppColors.textSecondary))),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

