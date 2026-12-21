import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
      if (mounted)
        setState(() {
          loading = false;
          error = 'Admin dashboard is unavailable.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(child: Text(error!))
        : RefreshIndicator(
            onRefresh: load,
            child: GridView.count(
              padding: const EdgeInsets.all(20),
              crossAxisCount: 2,
              children: counts.entries
                  .map(
                    (e) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              e.value.toString(),
                              style: Theme.of(context).textTheme.displaySmall,
                            ),
                            Text(e.key),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
    return Scaffold(
      appBar: AppBar(title: const Text('VLink Admin')),
      body: body,
    );
  }
}
