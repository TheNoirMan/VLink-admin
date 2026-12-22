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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Chat')),
    body: Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            itemBuilder: (_, i) => Align(
              alignment:
                  messages[i].senderId ==
                      ref.read(supabaseClientProvider)?.auth.currentUser?.id
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Card(
                color: messages[i].senderId ==
                        ref.read(supabaseClientProvider)?.auth.currentUser?.id
                    ? context.vlinkColors.brandTint
                    : Theme.of(context).colorScheme.surface,
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(messages[i].body),
                ),
              ),
            ),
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
                  decoration: const InputDecoration(hintText: 'Message'),
                ),
              ),
              IconButton(
                onPressed: sending ? null : send,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
          ),
        ),
      ],
    ),
  );
}
