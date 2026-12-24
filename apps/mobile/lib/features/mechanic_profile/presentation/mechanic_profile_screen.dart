import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/auth/session_controller.dart';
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
    final session = ref.watch(sessionControllerProvider);
    final mechanic = session.mechanic;
    final profile = session.profile;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Mechanic profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          VCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                VAvatar(name: mechanic?.shopName ?? profile?.fullName ?? 'Mechanic', size: 72, verified: mechanic?.status == MechanicStatus.approved),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MECHANIC PROFILE', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.primary, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                      const SizedBox(height: 4),
                      Text(mechanic?.shopName ?? profile?.fullName ?? 'Your shop', style: Theme.of(context).textTheme.titleLarge),
                      Text(mechanic?.status.wireValue ?? 'Pending verification'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VSectionTitle('Shop and work'),
          VCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ProfileLink(icon: Icons.storefront_outlined, label: 'Shop profile and services', onTap: () => context.push('/mechanic/profile/shop')),
                const Divider(height: 1, indent: 64),
                _ProfileLink(icon: Icons.price_change_outlined, label: 'My rates', onTap: () => context.push('/mechanic/rates')),
                const Divider(height: 1, indent: 64),
                _ProfileLink(icon: Icons.account_balance_wallet_outlined, label: 'Earnings and payouts', onTap: () => context.push('/mechanic/earnings')),
                const Divider(height: 1, indent: 64),
                _ProfileLink(icon: Icons.folder_copy_outlined, label: 'Documents and verification', onTap: () => context.push('/mechanic/profile/documents')),
                const Divider(height: 1, indent: 64),
                _ProfileLink(icon: Icons.history_outlined, label: 'Job history', onTap: () => context.push('/history')),
                const Divider(height: 1, indent: 64),
                _ProfileLink(icon: Icons.settings_outlined, label: 'Settings', onTap: () => context.push('/settings')),
              ],
            ),
          ),
          const VSectionTitle('Reviews and replies'),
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

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        minTileHeight: 58,
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );
}
