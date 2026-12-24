import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_navigation.dart';

class AdminAudit extends StatefulWidget {
  const AdminAudit({super.key});
  @override
  State<AdminAudit> createState() => _AdminAuditState();
}

class _AdminAuditState extends State<AdminAudit> {
  List<Map<String, dynamic>> rows = const [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await Supabase.instance.client
          .from('admin_actions')
          .select()
          .order('created_at', ascending: false)
          .limit(100);
      if (mounted) {
        setState(() {
          rows = r.map((e) => Map<String, dynamic>.from(e)).toList();
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Audit log'),
      actions: const [AdminNavigationActions()],
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: load,
            child: rows.isEmpty
                ? ListView(
                    padding: EdgeInsets.all(20),
                    children: [
                      SizedBox(height: 120),
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Icon(Icons.fact_check_outlined, size: 44),
                              SizedBox(height: 12),
                              Text('No audit events yet'),
                              Text('Administrative actions will appear here.'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final r = rows[i];
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.history_outlined),
                          title: Text(r['action'] ?? 'Action'),
                          subtitle: Text(
                            '${r['target_type'] ?? ''} ${r['target_id'] ?? ''}',
                          ),
                          trailing: Text(
                            (r['created_at'] ?? '').toString().substring(0, 10),
                          ),
                        ),
                      );
                    },
                  ),
          ),
  );
}
