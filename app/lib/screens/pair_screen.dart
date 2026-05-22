import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pair_provider.dart';
import '../widgets/app_card.dart';
import '../widgets/app_colors.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_badge.dart';

class PairScreen extends StatefulWidget {
  const PairScreen({super.key});

  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PairProvider>().listPairs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pair = context.watch<PairProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pairs')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Create',
                    icon: Icons.add,
                    onPressed: () =>
                        Navigator.pushNamed(context, '/pair/create'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SecondaryButton(
                    label: 'Join',
                    icon: Icons.qr_code_scanner_outlined,
                    onPressed: () =>
                        Navigator.pushNamed(context, '/pair/join'),
                  ),
                ),
              ],
            ),
          ),
          if (pair.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppCard(
                color: AppColors.error.withValues(alpha: 0.08),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(pair.error!,
                          style:
                              const TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<PairProvider>().listPairs(),
              child: pair.isLoading && pair.pairs.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : pair.pairs.isEmpty
                      ? _empty()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: pair.pairs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) =>
                              _pairTile(context, pair.pairs[i]),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    return LayoutBuilder(
      builder: (_, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.link_off,
                    size: 56, color: AppColors.textSecondary),
                const SizedBox(height: 12),
                Text(
                  'No pairs yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Create a pair to share location with another device, or join with a 6-digit code.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pairTile(BuildContext context, Map<String, dynamic> p) {
    final device = (p['pairedDevice'] as Map?) ?? const <String, dynamic>{};
    final name = device['name'] ?? device['model'] ?? 'Device';
    final mode = (p['mode'] ?? 'mutual').toString();
    final online = device['isActive'] == true;
    final id = (p['id'] ?? p['_id'])?.toString() ?? '';

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.phone_iphone, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name.toString(),
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  mode == 'master_slave' ? 'One-way' : 'Mutual',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          StatusBadge(online: online),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppColors.textSecondary),
            onPressed: id.isEmpty
                ? null
                : () => _confirmDelete(context, id, name.toString()),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remove pair?'),
        content: Text('Stop sharing location with $name?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<PairProvider>().deletePair(id);
    }
  }
}

