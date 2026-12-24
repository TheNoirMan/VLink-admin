import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/features/customer_request/data/request_repository.dart';
import 'package:vlink_mobile/features/mechanic_onboarding/data/mechanic_repository.dart';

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
        amount <= 0) {
      return;
    }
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

  Future<void> confirmCash() async {
    final repo = ref.read(mechanicRepositoryProvider);
    final amount = double.tryParse(price.text.trim());
    if (repo == null || amount == null || amount <= 0) return;
    setState(() => busy = true);
    final result = await repo.confirmCash(jobId: widget.jobId, amount: amount);
    if (!mounted) return;
    result.when(
      ok: (_) => setState(() => busy = false),
      err: (error) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizeAppError(error, VLinkLocalizations.of(context)))));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = job;
    if (current == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return VScaffold(
      title: 'Service job',
      actions: [
        IconButton(tooltip: 'Call customer', onPressed: () {}, icon: const Icon(Icons.call_outlined)),
        IconButton(tooltip: 'Open chat', onPressed: () => context.push('/job/${widget.jobId}/chat'), icon: const Icon(Icons.chat_bubble_outline)),
      ],
      children: [
        VOverline('Job progress', icon: Icons.build_circle_outlined),
        const SizedBox(height: 8),
        VCard(
          child: Row(
            children: [
              Expanded(child: Text('Current status', style: Theme.of(context).textTheme.titleMedium)),
              VStatusChip(
                current.status == JobStatus.inService ? VStatus.inProgress : VStatus.info,
                label: current.status.wireValue,
              ),
            ],
          ),
        ),
        const VSectionTitle('Work details'),
        if (current.status == JobStatus.accepted || current.status == JobStatus.enRoute)
          VCard(
            child: Row(
              children: [
                Icon(current.status == JobStatus.accepted ? Icons.hourglass_top_outlined : Icons.navigation_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    current.status == JobStatus.accepted
                        ? 'Waiting for the customer to confirm. You will be able to travel when the job advances.'
                        : 'Navigate to the customer. Mark arrived only when you are close to the pickup pin.',
                  ),
                ),
              ],
            ),
          ),
        if (current.status == JobStatus.accepted || current.status == JobStatus.enRoute) const SizedBox(height: 12),
        if (current.status == JobStatus.arrived)
          VButton(
            label: current.requiresQuote ? 'Start inspection' : 'Start service',
            icon: Icons.play_arrow_outlined,
            loading: busy,
            onPressed: () => action(current.requiresQuote ? 'inspect' : 'service'),
          ),
        if (current.status == JobStatus.inspecting) ...[
          VCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VField(label: 'Work item', hint: 'Describe the repair', onChanged: (value) => description.text = value),
                  const SizedBox(height: 12),
                  VField(label: 'Price', hint: '₹0', keyboardType: TextInputType.number, onChanged: (value) => price.text = value),
                  const SizedBox(height: 12),
                  VButton(label: 'Send quote', icon: Icons.send_outlined, loading: busy, onPressed: submitQuote),
                ],
              ),
          ),
        ],
        if (current.status == JobStatus.inService)
          VButton(label: 'Complete job', icon: Icons.check_circle_outline, loading: busy, onPressed: () => action('complete')),
        if (current.status == JobStatus.completed && current.paymentStatus == PaymentStatus.pending) ...[
          const VSectionTitle('Awaiting payment'),
          VCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cash received', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            const Text('Enter the amount received. VLink will confirm the payment on the server.'),
            const SizedBox(height: 12),
            VField(label: 'Amount received', hint: '₹0', keyboardType: TextInputType.number, onChanged: (value) => price.text = value),
            const SizedBox(height: 12),
            VButton(label: 'Confirm cash received', icon: Icons.payments_outlined, loading: busy, onPressed: confirmCash),
          ])),
        ],
        if (current.status == JobStatus.completed && current.paymentStatus == PaymentStatus.paid) ...[
          const VSectionTitle('Job summary'),
          VCard(child: Column(children: [
            Row(children: [const Expanded(child: Text('Payment')), VStatusChip(VStatus.completed, label: 'Paid')]),
            const Divider(height: 24),
            Row(children: [const Expanded(child: Text('Gross total')), Text(VLinkFormatters.inr(current.finalAmount ?? current.agreedPrice ?? 0), style: Theme.of(context).textTheme.titleMedium)]),
            const SizedBox(height: 8),
            const Text('Commission and net earnings are calculated by VLink and appear in Earnings.'),
          ])),
        ],
      ],
    );
  }
}
