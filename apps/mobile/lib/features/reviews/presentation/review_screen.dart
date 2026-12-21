import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Review service')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('How was your mechanic?'),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => IconButton(
                  onPressed: () => setState(() => rating = i + 1),
                  icon: Icon(i < rating ? Icons.star : Icons.star_border),
                ),
              ),
            ),
            TextField(controller: comment, maxLines: 4),
            FilledButton(
              onPressed: busy ? null : submit,
              child: Text(busy ? 'Submitting...' : 'Submit review'),
            ),
          ],
        ),
      ),
    );
  }
}
