import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({required this.jobId, super.key});
  final String jobId;
  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  int rating = 5;
  final comment = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final client = ref.read(supabaseClientProvider);
    if (client == null) return;
    setState(() => busy = true);
    try {
      await client.rpc<dynamic>(
        'submit_review',
        params: {
          'p_job_id': widget.jobId,
          'p_rating': rating,
          'p_comment': comment.text.trim().isEmpty ? null : comment.text.trim(),
        },
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review could not be submitted.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return VScaffold(
      title: 'Review service',
      children: [
        const VOverline('Your feedback', icon: Icons.favorite_outline),
        const SizedBox(height: 8),
        VCard(
          child: Column(
            children: [
              Text('How was your mechanic?', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) => IconButton(
                  tooltip: '${i + 1} star${i == 0 ? '' : 's'}',
                  onPressed: () => setState(() => rating = i + 1),
                  icon: Icon(i < rating ? Icons.star : Icons.star_border, size: 34, color: Theme.of(context).colorScheme.secondary),
                )),
              ),
              Text('$rating out of 5', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
        const VSectionTitle('Tell us more'),
        VCard(
          child: TextField(
            controller: comment,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Comment', hintText: 'What went well?'),
          ),
        ),
        const SizedBox(height: 16),
        VButton(label: 'Submit review', icon: Icons.check_circle_outline, loading: busy, onPressed: submit),
      ],
    );
  }
}
