import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});
  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  List<AppNotification> items = const [];
  RealtimeChannel? channel;
  @override
  void initState() {
    super.initState();
    Future.microtask(load);
  }

  Future<void> load() async {
    final client = ref.read(supabaseClientProvider);
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;
    final rows = await client
        .from('notifications')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(50);
    if (!mounted) return;
    setState(() => items = rows.map(AppNotification.fromJson).toList());
    channel = client
        .channel('notifications_${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: user.id,
          ),
          callback: (_) => load(),
        )
        .subscribe();
  }

  @override
  void dispose() {
    channel?.unsubscribe();
    super.dispose();
  }

  Future<void> markRead(AppNotification item) async {
    final client = ref.read(supabaseClientProvider);
    if (client == null || item.isRead) return;
    await client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', item.id);
    await load();
  }

  @override
  Widget build(BuildContext context) {
    final unread = items.where((item) => !item.isRead).length;
    return VScaffold(
      title: 'Notifications',
      actions: [
        IconButton(
          tooltip: 'Refresh notifications',
          onPressed: load,
          icon: const Icon(Icons.refresh_outlined),
        ),
      ],
      children: [
        VOverline(
          unread == 0 ? 'All caught up' : '$unread unread',
          icon: unread == 0 ? Icons.check_circle_outline : Icons.mark_email_unread_outlined,
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const VCard(
            child: VEmptyState(
              icon: Icons.notifications_none_outlined,
              title: 'No notifications yet',
              message: 'Job updates, messages, and account alerts will appear here.',
            ),
          )
        else
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VCard(
                color: item.isRead
                    ? null
                    : Theme.of(context).colorScheme.secondaryContainer.withAlpha(90),
                onTap: () => markRead(item),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item.isRead ? Icons.notifications_none : Icons.notifications_active,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: Theme.of(context).textTheme.titleSmall),
                          if (item.body?.isNotEmpty == true) ...[
                            const SizedBox(height: 4),
                            Text(item.body!, style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ],
                      ),
                    ),
                    if (!item.isRead)
                      Semantics(
                        label: 'Unread',
                        child: Container(
                          width: 9,
                          height: 9,
                          margin: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
