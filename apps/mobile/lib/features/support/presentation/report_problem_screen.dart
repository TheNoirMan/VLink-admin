import 'package:flutter/material.dart';
import 'package:vlink_core/vlink_core.dart';

class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key, required this.jobId});
  final String jobId;
  @override State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}
class _ReportProblemScreenState extends State<ReportProblemScreen> {
  String category = 'Service issue';
  final details = TextEditingController();
  @override void dispose() { details.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => VScaffold(title: 'Report a problem', children: [
    VOverline('Job ${widget.jobId.substring(0, 8)}', icon: Icons.flag_outlined),
    const SizedBox(height: 10),
    VCard(child: DropdownButtonFormField<String>(initialValue: category, decoration: const InputDecoration(labelText: 'Problem type'), items: const [DropdownMenuItem(value: 'Service issue', child: Text('Service issue')), DropdownMenuItem(value: 'Payment issue', child: Text('Payment issue')), DropdownMenuItem(value: 'Safety concern', child: Text('Safety concern')), DropdownMenuItem(value: 'Other', child: Text('Other'))], onChanged: (value) => setState(() => category = value ?? category))),
    const SizedBox(height: 12),
    VCard(child: TextField(controller: details, maxLines: 6, decoration: const InputDecoration(labelText: 'What happened?', hintText: 'Give us enough detail to investigate.'))),
    const SizedBox(height: 16),
    VButton(label: 'Submit report', icon: Icons.send_outlined, onPressed: () => Navigator.pop(context)),
  ]);
}
