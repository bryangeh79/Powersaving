import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/pair_provider.dart';
import '../widgets/app_card.dart';
import '../widgets/app_colors.dart';
import '../widgets/primary_button.dart';

class CreatePairScreen extends StatefulWidget {
  const CreatePairScreen({super.key});

  @override
  State<CreatePairScreen> createState() => _CreatePairScreenState();
}

class _CreatePairScreenState extends State<CreatePairScreen> {
  String _mode = 'mutual';
  String? _pairCode;
  String? _pairId;

  Future<void> _create() async {
    final result = await context.read<PairProvider>().createPair(_mode);
    if (!mounted) return;
    if (result != null) {
      setState(() {
        _pairCode = (result['pairCode'] ?? result['code'])?.toString();
        _pairId = (result['pairId'] ?? result['id'])?.toString();
      });
    } else {
      final err = context.read<PairProvider>().error;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pair = context.watch<PairProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Create pair')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_pairCode == null) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pairing mode',
                          style:
                              Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _modeTile(
                        value: 'mutual',
                        title: 'Mutual',
                        subtitle: 'Both devices share location with each other.',
                      ),
                      const Divider(height: 24),
                      _modeTile(
                        value: 'master_slave',
                        title: 'One-way',
                        subtitle:
                            'Only the other device shares location with you.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Generate code',
                  icon: Icons.qr_code_2,
                  loading: pair.isLoading,
                  onPressed: _create,
                ),
              ] else
                _codeCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeTile({
    required String value,
    required String title,
    required String subtitle,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => setState(() => _mode = value),
      child: Row(
        children: [
          Radio<String>(
            value: value,
            groupValue: _mode,
            onChanged: (v) => setState(() => _mode = v!),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _codeCard() {
    return AppCard(
      child: Column(
        children: [
          Text('Share this code',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'The other device has 10 minutes to join.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              _pairCode!,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                letterSpacing: 8,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Copy',
                  icon: Icons.copy,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _pairCode!));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Code copied')),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Done',
                  onPressed: () =>
                      Navigator.popUntil(context, ModalRoute.withName('/pair')),
                ),
              ),
            ],
          ),
          if (_pairId != null) ...[
            const SizedBox(height: 12),
            Text(
              'Pair ID: $_pairId',
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

