import 'package:flutter/material.dart';
import 'package:vlink_core/vlink_core.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) => VScaffold(title: 'Help and support', children: [
        const VOverline('Help centre', icon: Icons.help_outline),
        const VSectionTitle('Frequently asked questions'),
        for (final item in const [('How do I track my mechanic?', 'Open the active job from Home. The map shows the mechanic, route, ETA, and chat action.'), ('When can I cancel for free?', 'Cancellation is free before GPS-verified mechanic arrival.'), ('How are payments confirmed?', 'Online and cash payments are confirmed by the server.')])
          Padding(padding: const EdgeInsets.only(bottom: 10), child: VCard(child: ExpansionTile(title: Text(item.$1), children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: Text(item.$2))]))),
        const VSectionTitle('Contact support'),
        const VCard(child: Text('Include your job reference and a short description when contacting support.')),
        const SizedBox(height: 12),
        VButton(label: 'Send feedback', icon: Icons.rate_review_outlined, onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FeedbackScreen()))),
      ]);
}

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final controller = TextEditingController();
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => VScaffold(title: 'Feedback', children: [
        const VOverline('Make VLink better', icon: Icons.rate_review_outlined),
        VCard(child: TextField(controller: controller, maxLines: 6, decoration: const InputDecoration(labelText: 'Your feedback', hintText: 'Tell us what would make this experience better.'))),
        const SizedBox(height: 16),
        VButton(label: 'Submit feedback', icon: Icons.send_outlined, onPressed: () => Navigator.pop(context)),
      ]);
}
