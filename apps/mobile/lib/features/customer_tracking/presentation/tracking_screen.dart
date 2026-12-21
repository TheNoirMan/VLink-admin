import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/features/customer_request/data/request_repository.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({required this.jobId, super.key});
  final String jobId;
  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  JobDetail? _job;
  StreamSubscription<JobDetail>? _sub;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final repo = ref.read(requestRepositoryProvider);
    if (repo == null) return;
    final first = await repo.fetchJob(widget.jobId);
    if (!mounted) return;
    first.when(
      ok: (job) {
        if (job != null) setState(() => _job = job);
      },
      err: (_) {},
    );
    _sub = repo.watchJob(widget.jobId).listen((job) {
      if (mounted) setState(() => _job = job);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _transition(String action) async {
    final repo = ref.read(requestRepositoryProvider);
    if (repo == null) return;
    setState(() => _busy = true);
    final result = switch (action) {
      'confirm' => await repo.customerConfirmJob(widget.jobId),
      'travel' => await repo.startTravel(widget.jobId),
      'approve' => await repo.respondQuote(widget.jobId, true),
      'reject' => await repo.respondQuote(widget.jobId, false),
      _ => await repo.markArrived(widget.jobId),
    };
    if (!mounted) return;
    result.when(
      ok: (job) => setState(() {
        _job = job;
        _busy = false;
      }),
      err: (e) {
        setState(() => _busy = false);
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
    final job = _job;
    return Scaffold(
      appBar: AppBar(title: const Text('Live service')),
      body: job == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: Container(
                    color: context.vlinkColors.brandTint,
                    alignment: Alignment.center,
                    child: const Icon(Icons.map_outlined, size: 88),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Status: ${job.status.wireValue}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      if (job.status == JobStatus.accepted)
                        FilledButton(
                          onPressed: _busy
                              ? null
                              : () => _transition('confirm'),
                          child: const Text('Confirm mechanic'),
                        ),
                      if (job.status == JobStatus.accepted &&
                          job.mechanicId != null)
                        OutlinedButton(
                          onPressed: _busy ? null : () => _transition('travel'),
                          child: const Text('Start travel'),
                        ),
                      if (job.status == JobStatus.enRoute)
                        OutlinedButton(
                          onPressed: _busy ? null : () => _transition('arrive'),
                          child: const Text("I've arrived"),
                        ),
                      if (job.status == JobStatus.quoted) ...[
                        FilledButton(
                          onPressed: _busy
                              ? null
                              : () => _transition('approve'),
                          child: const Text('Approve quote'),
                        ),
                        OutlinedButton(
                          onPressed: _busy ? null : () => _transition('reject'),
                          child: const Text('Reject quote'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
