import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_navigation.dart';

class AdminServices extends StatefulWidget {
  const AdminServices({super.key});
  @override
  State<AdminServices> createState() => _AdminServicesState();
}

class _AdminServicesState extends State<AdminServices> {
  List<Map<String, dynamic>> rows = const [];
  bool loading = true;
  bool failed = false;

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    try {
      final result = await Supabase.instance.client
          .from('service_price_bands').select().order('service_id');
      if (mounted) {
        setState(() { rows = result.map((e) => Map<String, dynamic>.from(e)).toList(); loading = false; });
      }
    } catch (_) {
      if (mounted) setState(() { loading = false; failed = true; });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Services and price bands'), actions: const [AdminNavigationActions()]),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: load,
                child: failed
                    ? _StateMessage(
                        icon: Icons.cloud_off_outlined,
                        title: 'Could not load price bands',
                        action: FilledButton.icon(
                          onPressed: load,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try again'),
                        ),
                      )
                    : rows.isEmpty
                    ? ListView(padding: const EdgeInsets.all(24), children: const [SizedBox(height: 120), Center(child: Text('No price bands configured.'))])
                    : ListView.separated(
                        padding: const EdgeInsets.all(16), itemCount: rows.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final row = rows[i];
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
                            child: ListTile(
                              leading: const Icon(Icons.price_change_outlined),
                              title: Text('Service ${row['service_id'] ?? '—'}'),
                              subtitle: Text('${row['vehicle_type'] ?? 'all'} · ${row['min_price'] ?? 0} – ${row['max_price'] ?? 0}'),
                              trailing: Icon(row['is_active'] == false ? Icons.pause_circle_outline : Icons.check_circle_outline),
                            ),
                          );
                        },
                      ),
              ),
      );
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.icon, required this.title, required this.action});

  final IconData icon;
  final String title;
  final Widget action;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 96),
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Center(child: Text(title, textAlign: TextAlign.center)),
          const SizedBox(height: 16),
          Center(child: action),
        ],
      );
}
