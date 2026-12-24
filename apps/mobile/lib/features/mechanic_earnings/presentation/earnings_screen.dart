import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
import 'package:vlink_mobile/features/mechanic_onboarding/data/mechanic_repository.dart';

class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});
  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen> {
  double balance = 0;
  List<LedgerEntry> ledger = const [];
  List<PayoutRecord> payouts = const [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    Future.microtask(load);
  }

  Future<void> load() async {
    final repo = ref.read(mechanicRepositoryProvider);
    final id = ref.read(sessionControllerProvider).profile?.id;
    if (repo == null || id == null) return;
    final b = await repo.fetchBalance(id);
    final l = await repo.fetchLedger(id);
    final p = await repo.fetchPayouts(id);
    if (!mounted) return;
    setState(() {
      balance = b.when(ok: (v) => v, err: (_) => 0);
      ledger = l.when(ok: (v) => v, err: (_) => const []);
      payouts = p.when(ok: (v) => v, err: (_) => const []);
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final positive = balance >= 0;
    return VScaffold(
      title: 'Earnings & payouts',
      actions: [
        IconButton(tooltip: 'Refresh earnings', onPressed: load, icon: const Icon(Icons.refresh_outlined)),
      ],
      children: [
        const VOverline('Your money', icon: Icons.account_balance_wallet_outlined),
        const SizedBox(height: 8),
        VCard(
          color: positive ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.errorContainer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Current balance', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(VLinkFormatters.inr(balance), style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(positive ? 'Available for payout' : 'Commission owed to VLink'),
            ],
          ),
        ),
        if (!positive) ...[
          const SizedBox(height: 12),
          VStatusChip(VStatus.cancelled, label: 'Dues may block new jobs'),
        ],
        const VSectionTitle('Ledger'),
        if (ledger.isEmpty)
          const VCard(child: VEmptyState(icon: Icons.receipt_long_outlined, title: 'No ledger entries yet'))
        else
          VCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < ledger.length; i++) ...[
                  ListTile(
                    leading: Icon(ledger[i].netAmount >= 0 ? Icons.arrow_downward : Icons.arrow_upward),
                    title: Text(ledger[i].entryType),
                    subtitle: Text(ledger[i].note ?? ''),
                    trailing: Text(VLinkFormatters.inr(ledger[i].netAmount)),
                  ),
                  if (i < ledger.length - 1) const Divider(height: 1, indent: 64),
                ],
              ],
            ),
          ),
        const VSectionTitle('Payout history'),
        if (payouts.isEmpty)
          const VCard(child: VEmptyState(icon: Icons.payments_outlined, title: 'No payouts yet'))
        else
          VCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < payouts.length; i++) ...[
                  ListTile(
                    leading: const Icon(Icons.payments_outlined),
                    title: Text(payouts[i].status.wireValue),
                    subtitle: Text(payouts[i].reference ?? ''),
                    trailing: Text(VLinkFormatters.inr(payouts[i].amount)),
                  ),
                  if (i < payouts.length - 1) const Divider(height: 1, indent: 64),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
