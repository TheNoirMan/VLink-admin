import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});
  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  List<Map<String, dynamic>> rows = const [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    Future.microtask(load);
  }

  Future<void> load() async {
    final client = ref.read(supabaseClientProvider);
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;
    final result = await client
        .from('jobs')
        .select('id,status,payment_status,final_amount,created_at')
        .or('customer_id.eq.${user.id},mechanic_id.eq.${user.id}')
        .inFilter('status', const ['completed', 'paid', 'cancelled', 'expired'])
        .order('created_at', ascending: false)
        .limit(50);
    if (mounted) {
      setState(() {
        rows = result.map((e) => Map<String, dynamic>.from(e)).toList();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = rows.isEmpty
        ? ListView(
            children: [
              SizedBox(height: 120),
              VCard(
                child: VEmptyState(
                  icon: Icons.history_outlined,
                  title: 'No previous jobs yet',
                  message: 'Completed jobs and receipts will appear here.',
                ),
              ),
            ],
          )
        : ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final row = rows[i];
              return InkWell(
                onTap: () => context.push('/job/${row['id']}/detail'),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      child: const Icon(Icons.directions_car_outlined),
                    ),
                    title: Text('Job ${row['id'].toString().substring(0, 8)}'),
                    subtitle: Text(
                      '${row['status']} • ${row['payment_status']}',
                    ),
                    trailing: Text('₹${row['final_amount'] ?? 0}'),
                  ),
                ),
              );
            },
          );
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(onRefresh: load, child: content),
    );
  }
}
