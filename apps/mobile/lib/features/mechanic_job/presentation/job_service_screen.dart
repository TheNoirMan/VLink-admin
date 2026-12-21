import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/features/customer_request/data/request_repository.dart';

class JobServiceScreen extends ConsumerStatefulWidget {
  const JobServiceScreen({required this.jobId, super.key});
  final String jobId;
  @override
  ConsumerState<JobServiceScreen> createState() => _JobServiceScreenState();
}

class _JobServiceScreenState extends ConsumerState<JobServiceScreen> {
  JobDetail? job;
  bool busy = false;
  StreamSubscription<JobDetail>? sub;
  final description = TextEditingController();
  final price = TextEditingController();
  @override
  void dispose() {
    description.dispose();
    price.dispose();
    sub?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(load);
  }

  Future<void> load() async {
    final repo = ref.read(requestRepositoryProvider);
    if (repo == null) return;
    final result = await repo.fetchJob(widget.jobId);
    if (!mounted) return;
    result.when(
      ok: (value) {
        if (value != null) setState(() => job = value);
      },
      err: (_) {},
    );
    sub = repo.watchJob(widget.jobId).listen((value) {
      if (mounted) setState(() => job = value);
    });
  }

  Future<void> action(String name) async {
    final repo = ref.read(requestRepositoryProvider);
    if (repo == null) return;
    setState(() => busy = true);
    final result = switch (name) {
      'inspect' => await repo.startInspection(widget.jobId),
      'service' => await repo.beginService(widget.jobId),
      _ => await repo.completeJob(widget.jobId),
    };
    if (!mounted) return;
    result.when(
      ok: (value) => setState(() {
        job = value;
        busy = false;
      }),
      err: (e) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizeAppError(e, VLinkLocalizations.of(context))),
          ),
        );
      },
    );
  }

  Future<void> submitQuote() async {
    final repo = ref.read(requestRepositoryProvider);
    final amount = double.tryParse(price.text.trim());
    if (repo == null ||
        description.text.trim().isEmpty ||
        amount == null ||
        amount <= 0)
      return;
    setState(() => busy = true);
    final result = await repo.submitQuote(widget.jobId, [
      {
        'kind': 'labour',
        'description': description.text.trim(),
        'qty': 1,
        'unit_price': amount,
      },
    ]);
    if (!mounted) return;
    result.when(
      ok: (value) {
        setState(() {
          job = value;
          busy = false;
        });
        description.clear();
        price.clear();
      },
      err: (e) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizeAppError(e, VLinkLocalizations.of(context))),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = job;
    return Scaffold(
      appBar: AppBar(title: const Text('Service job')),
      body: current == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Status: ${current.status.wireValue}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  if (current.status == JobStatus.arrived)
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () => action(
                              current.requiresQuote ? 'inspect' : 'service',
                            ),
                      child: Text(
                        current.requiresQuote
                            ? 'Start inspection'
                            : 'Start service',
                      ),
                    ),
                  if (current.status == JobStatus.inspecting) ...[
                    TextField(
                      controller: description,
                      decoration: const InputDecoration(labelText: 'Work item'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: busy ? null : submitQuote,
                      child: const Text('Send quote'),
                    ),
                  ],
                  if (current.status == JobStatus.inService)
                    FilledButton(
                      onPressed: busy ? null : () => action('complete'),
                      child: const Text('Complete job'),
                    ),
                ],
              ),
            ),
    );
  }
}
