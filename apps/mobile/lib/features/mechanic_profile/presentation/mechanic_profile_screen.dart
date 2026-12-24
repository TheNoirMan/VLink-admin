import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

class MechanicProfileScreen extends ConsumerStatefulWidget {
  const MechanicProfileScreen({super.key});
  @override
  ConsumerState<MechanicProfileScreen> createState() =>
      _MechanicProfileScreenState();
}

class _MechanicProfileScreenState extends ConsumerState<MechanicProfileScreen> {
  List<Map<String, dynamic>> reviews = const [];
  final reply = TextEditingController();
  @override
  void initState() {
    super.initState();
    Future.microtask(load);
  }

  @override
  void dispose() {
    reply.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final c = ref.read(supabaseClientProvider);
    final id = c?.auth.currentUser?.id;
    if (c == null || id == null) return;
    final r = await c
        .from('reviews')
        .select()
        .eq('mechanic_id', id)
        .order('created_at', ascending: false);
    if (mounted) {
      setState(
        () => reviews = r.map((e) => Map<String, dynamic>.from(e)).toList(),
      );
    }
  }

  Future<void> send(String id) async {
    final c = ref.read(supabaseClientProvider);
    if (c == null || reply.text.trim().isEmpty) return;
    await c.rpc<dynamic>(
      'reply_to_review',
      params: {'p_review_id': id, 'p_reply': reply.text.trim()},
    );
    reply.clear();
    await load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mechanic profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          VButton(
            label: 'Settings',
            icon: Icons.settings_outlined,
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(height: 16),
          const Text(
            'Customer reviews',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          ...reviews.map(
            (r) => Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rating: ${r['rating'] ?? 0}'),
                    if (r['comment'] != null) Text(r['comment'].toString()),
                    if (r['mechanic_reply'] != null)
                      Text('Reply: ${r['mechanic_reply']}'),
                    if (r['mechanic_reply'] == null)
                      Row(
                        children: [
                          Expanded(child: TextField(controller: reply)),
                          IconButton(
                            onPressed: () => send(r['id'].toString()),
                            icon: const Icon(Icons.send),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
