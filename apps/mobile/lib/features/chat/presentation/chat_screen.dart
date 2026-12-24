import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({required this.jobId, super.key});
  final String jobId;
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final input = TextEditingController();
  final messages = <ChatMessage>[];
  RealtimeChannel? channel;
  bool sending = false;
  @override
  void initState() {
    super.initState();
    Future.microtask(load);
  }

  Future<void> load() async {
    final client = ref.read(supabaseClientProvider);
    if (client == null) return;
    final rows = await client
        .from('messages')
        .select()
        .eq('job_id', widget.jobId)
        .order('created_at');
    if (!mounted) return;
    setState(() => messages.addAll(rows.map(ChatMessage.fromJson)));
    await client.rpc<dynamic>(
      'mark_messages_read',
      params: {'p_job_id': widget.jobId},
    );
    channel = client
        .channel('chat_${widget.jobId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'job_id',
            value: widget.jobId,
          ),
          callback: (payload) {
            if (mounted) {
              setState(
                () => messages.add(ChatMessage.fromJson(payload.newRecord)),
              );
            }
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    channel?.unsubscribe();
    input.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final text = input.text.trim();
    final client = ref.read(supabaseClientProvider);
    final user = client?.auth.currentUser;
    if (text.isEmpty || client == null || user == null || sending) return;
    setState(() => sending = true);
    try {
      await client.from('messages').insert({
        'job_id': widget.jobId,
        'sender_id': user.id,
        'body': text,
      });
      input.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message could not be sent.')),
        );
      }
    }
    if (mounted) setState(() => sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.read(supabaseClientProvider)?.auth.currentUser?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        actions: [
          IconButton(
            tooltip: 'Call mechanic',
            onPressed: () {},
            icon: const Icon(Icons.call_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: VEmptyState(
                      icon: Icons.chat_bubble_outline,
                      title: 'Start the conversation',
                      message: 'Send a message to coordinate your roadside assistance.',
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                    itemCount: messages.length,
                    itemBuilder: (_, i) {
                      final mine = messages[i].senderId == currentUser;
                      return Align(
                        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 310),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: mine
                                ? Theme.of(context).colorScheme.secondaryContainer
                                : Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(mine ? 18 : 4),
                              bottomRight: Radius.circular(mine ? 4 : 18),
                            ),
                          ),
                          child: Text(messages[i].body),
                        ),
                      );
                    },
                  ),
          ),
        Material(
          elevation: 8,
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: input,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => send(),
                  decoration: InputDecoration(
                    hintText: 'Message',
                    prefixIcon: const Icon(Icons.chat_outlined),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Send message',
                onPressed: sending ? null : send,
                icon: sending
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
              ),
            ],
          ),
          ),
        ),
      ],
      ),
    );
  }
}
