import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_navigation.dart';

class AdminRecords extends StatefulWidget {
  const AdminRecords({super.key});
  @override
  State<AdminRecords> createState() => _AdminRecordsState();
}

class _AdminRecordsState extends State<AdminRecords> {
  List<Map<String, dynamic>> mechanics = const [], customers = const [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final c = Supabase.instance.client;
      final m = await c
          .from('mechanics')
          .select('user_id,shop_name,status,experience_years')
          .order('created_at', ascending: false);
      final p = await c
          .from('profiles')
          .select('id,full_name,email,phone,is_blocked')
          .eq('role', 'customer')
          .order('created_at', ascending: false);
      if (mounted) {
        setState(() {
          mechanics = m.map((e) => Map<String, dynamic>.from(e)).toList();
          customers = p.map((e) => Map<String, dynamic>.from(e)).toList();
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> mechanicStatus(String id, String status) async {
    await Supabase.instance.client.rpc<dynamic>(
      'admin_set_mechanic_status',
      params: {'p_mechanic_id': id, 'p_status': status, 'p_note': null},
    );
    await load();
  }

  Future<void> blockCustomer(String id, bool blocked) async {
    await Supabase.instance.client.rpc<dynamic>(
      'admin_block_user',
      params: {'p_user_id': id, 'p_blocked': blocked, 'p_note': null},
    );
    await load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Admin records'),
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
                  'Mechanics',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                ...mechanics.map(
                  (m) => Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(top: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.build_outlined),
                      ),
                      title: Text(m['shop_name'] ?? 'Unnamed shop'),
                      subtitle: Text(
                        '${m['status']} • ${m['experience_years'] ?? 0} years',
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (s) => mechanicStatus(m['user_id'], s),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'approved',
                            child: Text('Approve'),
                          ),
                          PopupMenuItem(
                            value: 'rejected',
                            child: Text('Reject'),
                          ),
                          PopupMenuItem(
                            value: 'suspended',
                            child: Text('Suspend'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(),
                Text(
                  'Customers',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                ...customers.map(
                  (p) => Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(top: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(p['full_name'] ?? 'Unnamed customer'),
                      subtitle: Text(p['email'] ?? p['phone'] ?? ''),
                      trailing: TextButton(
                        onPressed: () =>
                            blockCustomer(p['id'], p['is_blocked'] != true),
                        child: Text(
                          p['is_blocked'] == true ? 'Unblock' : 'Block',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
  );
}
