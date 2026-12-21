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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Earnings & payouts')),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    title: const Text('Current balance'),
                    subtitle: Text(
                      balance >= 0
                          ? 'Available for payout'
                          : 'Commission owed to VLink',
                    ),
                    trailing: Text(
                      VLinkFormatters.inr(balance),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Ledger', style: Theme.of(context).textTheme.titleMedium),
                ...ledger.map(
                  (e) => ListTile(
                    title: Text(e.entryType),
                    subtitle: Text(e.note ?? ''),
                    trailing: Text(VLinkFormatters.inr(e.netAmount)),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Payout history',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                ...payouts.map(
                  (p) => ListTile(
                    title: Text(p.status.wireValue),
                    subtitle: Text(p.reference ?? ''),
                    trailing: Text(VLinkFormatters.inr(p.amount)),
                  ),
                ),
              ],
            ),
          ),
  );
}
