import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_navigation.dart';

class AdminFinance extends StatefulWidget {
  const AdminFinance({super.key});
  @override
  State<AdminFinance> createState() => _AdminFinanceState();
}

class _AdminFinanceState extends State<AdminFinance> {
  List<Map<String, dynamic>> fees = const [],
      flags = const [],
      payouts = const [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final c = Supabase.instance.client;
    try {
      final f = await c
          .from('customer_fees_due')
          .select()
          .eq('status', 'open')
          .order('created_at', ascending: false);
      final g = await c
          .from('payment_flags')
          .select()
          .eq('resolved', false)
          .order('created_at', ascending: false);
      final p = await c
          .from('payouts')
          .select()
          .order('created_at', ascending: false)
          .limit(50);
      if (mounted) {
        setState(() {
          fees = f.map((e) => Map<String, dynamic>.from(e)).toList();
          flags = g.map((e) => Map<String, dynamic>.from(e)).toList();
          payouts = p.map((e) => Map<String, dynamic>.from(e)).toList();
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> rpc(String name, Map<String, dynamic> params) async {
    await Supabase.instance.client.rpc<dynamic>(name, params: params);
    await load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Finance operations'),
      actions: const [AdminNavigationActions()],
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Open customer fees',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                ...fees.map(
                  (f) => Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(top: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: Text('₹${f['amount'] ?? 0}'),
                      subtitle: Text(f['job_id']?.toString() ?? ''),
                      trailing: TextButton(
                        onPressed: () => rpc('admin_waive_fee', {
                          'p_fee_id': f['id'],
                          'p_note': 'Reviewed by admin',
                        }),
                        child: const Text('Waive'),
                      ),
                    ),
                  ),
                ),
                const Divider(),
                Text(
                  'Payment flags',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                ...flags.map(
                  (f) => Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(top: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(f['flag_type'] ?? 'Flag'),
                      subtitle: Text(f['job_id']?.toString() ?? ''),
                      trailing: TextButton(
                        onPressed: () => rpc('admin_resolve_flag', {
                          'p_flag_id': f['id'],
                          'p_note': 'Reviewed by admin',
                        }),
                        child: const Text('Resolve'),
                      ),
                    ),
                  ),
                ),
                const Divider(),
                Text('Payouts', style: Theme.of(context).textTheme.titleLarge),
                ...payouts.map(
                  (p) => Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(top: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.payments_outlined),
                      title: Text('${p['status']} • ₹${p['amount'] ?? 0}'),
                      subtitle: Text(p['reference'] ?? ''),
                      trailing: PopupMenuButton<String>(
                        onSelected: (s) {
                          if (s == 'approve') {
                            rpc('admin_approve_payout', {
                              'p_payout_id': p['id'],
                            });
                          }
                          if (s == 'paid') {
                            rpc('admin_mark_payout_paid', {
                              'p_payout_id': p['id'],
                              'p_reference': 'Admin recorded',
                            });
                          }
                          if (s == 'fail') {
                            rpc('admin_fail_payout', {
                              'p_payout_id': p['id'],
                              'p_reason': 'Admin review',
                            });
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'approve',
                            child: Text('Approve'),
                          ),
                          PopupMenuItem(
                            value: 'paid',
                            child: Text('Mark paid'),
                          ),
                          PopupMenuItem(value: 'fail', child: Text('Fail')),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
  );
}
