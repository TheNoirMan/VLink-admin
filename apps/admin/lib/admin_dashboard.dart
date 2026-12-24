import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_navigation.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool loading = true;
  String? error;
  final counts = <String, int>{};
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (mounted) setState(() { loading = true; error = null; counts.clear(); });
    try {
      final c = Supabase.instance.client;
      final user = c.auth.currentUser;
      if (user == null) throw StateError('not_authenticated');
      final profile = await c
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .single();
      if (profile['role'] != 'admin') throw StateError('not_authorized');
      counts['Pending mechanics'] =
          (await c.from('mechanics').select('id').eq('status', 'pending'))
              .length;
      counts['Open jobs'] = (await c.from('jobs').select('id').inFilter(
        'status',
        const [
          'requested',
          'accepted',
          'en_route',
          'arrived',
          'inspecting',
          'quoted',
          'in_service',
        ],
      )).length;
      counts['Open fees'] =
          (await c.from('customer_fees_due').select('id').eq('status', 'open'))
              .length;
      if (mounted) setState(() => loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'Admin dashboard is unavailable.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                Text(error!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(onPressed: load, icon: const Icon(Icons.refresh), label: const Text('Try again')),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: load,
            child: GridView.count(
              padding: const EdgeInsets.all(20),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: counts.entries
                  .map(
                    (e) => Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              e.key == 'Open jobs'
                                  ? Icons.route_outlined
                                  : e.key == 'Pending mechanics'
                                  ? Icons.verified_user_outlined
                                  : Icons.payments_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            Text(
                              e.value.toString(),
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              e.key,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
    return Scaffold(
      appBar: AppBar(
        title: const Text('VLink Admin'),
        actions: const [AdminNavigationActions()],
      ),
      body: body,
    );
  }
}
