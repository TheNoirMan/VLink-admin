import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
      if (mounted)
        setState(() {
          rows = r.map((e) => Map<String, dynamic>.from(e)).toList();
          loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Audit log')),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: load,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, i) {
                final r = rows[i];
                return ListTile(
                  title: Text(r['action'] ?? 'Action'),
                  subtitle: Text(
                    '${r['target_type'] ?? ''} ${r['target_id'] ?? ''}',
                  ),
                  trailing: Text(
                    (r['created_at'] ?? '').toString().substring(0, 10),
                  ),
                );
              },
            ),
          ),
  );
}
