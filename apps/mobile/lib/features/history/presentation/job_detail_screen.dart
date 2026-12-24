import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/features/customer_request/data/request_repository.dart';

class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({super.key, required this.jobId});
  final String jobId;
  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  JobDetail? job;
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
    result.when(ok: (value) => setState(() => job = value), err: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final current = job;
    if (current == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return VScaffold(
      title: 'Job detail',
      actions: [
        IconButton(
          tooltip: 'Refresh',
          onPressed: load,
          icon: const Icon(Icons.refresh_outlined),
        ),
      ],
      children: [
        VOverline('Receipt', icon: Icons.receipt_long_outlined),
        const SizedBox(height: 10),
        VCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Job ${current.id.substring(0, 8)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              VStatusChip(
                current.status == JobStatus.completed
                    ? VStatus.completed
                    : current.status == JobStatus.cancelled
                    ? VStatus.cancelled
                    : VStatus.info,
                label: current.status.wireValue,
              ),
              const SizedBox(height: 12),
              Text(current.pickupAddress ?? 'Pickup location not available'),
            ],
          ),
        ),
        const VSectionTitle('Payment'),
        VCard(
          child: Row(
            children: [
              Expanded(child: Text('Payment status')),
              VStatusChip(
                current.paymentStatus == PaymentStatus.paid
                    ? VStatus.completed
                    : VStatus.pending,
                label: current.paymentStatus.wireValue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        VCard(
          child: Row(
            children: [
              Expanded(child: Text('Total')),
              Text(
                VLinkFormatters.inr(
                  current.finalAmount ?? current.agreedPrice ?? 0,
                ),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        if (current.paymentStatus == PaymentStatus.paid) ...[
          const SizedBox(height: 16),
          VButton(
            label: 'Rate service',
            icon: Icons.star_outline,
            onPressed: () => context.push('/review/${current.id}'),
          ),
        ],
        const SizedBox(height: 10),
        VButton(label: 'Report a problem', icon: Icons.flag_outlined, kind: VButtonKind.outline, onPressed: () => context.push('/job/${current.id}/report')),
      ],
    );
  }
}
