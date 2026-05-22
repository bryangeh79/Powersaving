import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/subscription_provider.dart';
import '../widgets/app_card.dart';
import '../widgets/app_colors.dart';
import '../widgets/primary_button.dart';

class PricingScreen extends StatefulWidget {
  const PricingScreen({super.key});

  @override
  State<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends State<PricingScreen> {
  String _selected = 'pro';
  int _extraPairs = 0;

  static const _plans = <String, _Plan>{
    'free': _Plan(
      name: 'Free',
      price: '\$0',
      cadence: '/forever',
      basePairs: 1,
      features: [
        '1 device pair',
        '7 days location history',
        'Basic alerts',
      ],
    ),
    'pro': _Plan(
      name: 'Pro',
      price: '\$4.99',
      cadence: '/month',
      basePairs: 3,
      featured: true,
      features: [
        '3 device pairs included',
        '30 days location history',
        'Real-time tracking',
        'Battery alerts',
      ],
    ),
    'family': _Plan(
      name: 'Family',
      price: '\$9.99',
      cadence: '/month',
      basePairs: 6,
      features: [
        '6 device pairs included',
        '90 days location history',
        'Geofencing',
        'Priority support',
      ],
    ),
  };

  Future<void> _checkout() async {
    final plan = _plans[_selected]!;
    if (_selected == 'free') {
      Navigator.pop(context);
      return;
    }
    final url = await context.read<SubscriptionProvider>().createCheckoutUrl(
          basePairs: plan.basePairs,
          extraPairs: _extraPairs,
        );
    if (!mounted) return;
    if (url != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Checkout: $url')),
      );
    } else {
      final err = context.read<SubscriptionProvider>().error;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Plans & pricing')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Choose your plan',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Upgrade or downgrade any time.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          ..._plans.entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _planCard(e.key, e.value),
              )),
          const SizedBox(height: 8),
          if (_selected != 'free') _extraCard(),
          const SizedBox(height: 16),
          PrimaryButton(
            label: _selected == 'free'
                ? 'Stay on Free'
                : 'Continue to checkout',
            icon: _selected == 'free' ? Icons.check : Icons.arrow_forward,
            loading: sub.isLoading,
            onPressed: _checkout,
          ),
          const SizedBox(height: 12),
          Text(
            'Cancel anytime. Subscriptions renew automatically.',
            textAlign: TextAlign.center,
            style:
                TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _planCard(String key, _Plan plan) {
    final selected = _selected == key;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => setState(() => _selected = key),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(plan.name,
                    style: Theme.of(context).textTheme.titleLarge),
                if (plan.featured) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Popular',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
                const Spacer(),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(plan.price,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w700)),
                Text(plan.cadence,
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 12),
            ...plan.features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          size: 18, color: AppColors.success),
                      const SizedBox(width: 8),
                      Expanded(child: Text(f)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _extraCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Extra device pairs',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '+\$1.99 each / month',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _extraPairs > 0
                    ? () => setState(() => _extraPairs--)
                    : null,
              ),
              Text('$_extraPairs',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: _extraPairs < 20
                    ? () => setState(() => _extraPairs++)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Plan {
  final String name;
  final String price;
  final String cadence;
  final int basePairs;
  final List<String> features;
  final bool featured;

  const _Plan({
    required this.name,
    required this.price,
    required this.cadence,
    required this.basePairs,
    required this.features,
    this.featured = false,
  });
}

