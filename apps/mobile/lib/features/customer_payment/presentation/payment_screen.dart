import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:vlink_core/vlink_core.dart';
import 'package:vlink_mobile/core/supabase/supabase_provider.dart';
import 'package:vlink_mobile/features/customer_payment/data/payment_repository.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({required this.job, super.key});
  final JobDetail job;
  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final _razorpay = Razorpay();
  bool _loading = false;
  String? _message;
  @override
  void initState() {
    super.initState();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _startPayment() async {
    final client = ref.read(supabaseClientProvider);
    if (client == null) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final order = await PaymentRepository(client)
          .createOrder(jobId: widget.job.id);
      _razorpay.open({
        'key': order.keyId,
        'amount': order.amountPaise,
        'currency': order.currency,
        'name': 'VLink',
        'description': 'Roadside assistance',
        'order_id': order.orderId,
        'retry': {'enabled': true, 'max_count': 2},
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _message = 'Unable to start payment. Please try again.';
        });
      }
    }
  }

  Future<void> _declareCash() async {
    final controller = TextEditingController(
      text: (widget.job.finalAmount ?? 0).toStringAsFixed(2),
    );
    final amount = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(VLinkLocalizations.of(context).cashCheckTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: VLinkLocalizations.of(context).cashReceivedAmountLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, double.tryParse(controller.text.trim())),
            child: Text(VLinkLocalizations.of(context).confirmCashAmount),
          ),
        ],
      ),
    );
    controller.dispose();
    if (amount == null || amount <= 0) return;
    final client = ref.read(supabaseClientProvider);
    if (client == null) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await PaymentRepository(client)
          .declareCash(jobId: widget.job.id, amount: amount);
      if (mounted) {
        setState(() {
          _loading = false;
          _message = 'Cash amount submitted for confirmation.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _message = 'Unable to confirm the cash amount. Please try again.';
        });
      }
    }
  }

  Future<void> _onSuccess(PaymentSuccessResponse response) async {
    final client = ref.read(supabaseClientProvider);
    if (client == null ||
        response.orderId == null ||
        response.paymentId == null ||
        response.signature == null) {
      return;
    }
    setState(() {
      _loading = true;
      _message = 'Confirming your payment…';
    });
    try {
      await PaymentRepository(client).verifyPayment(
        orderId: response.orderId!,
        paymentId: response.paymentId!,
        signature: response.signature!,
      );
      if (mounted) {
        setState(() {
          _loading = false;
          _message = 'Payment received. Confirmation is being updated.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _message = 'Payment received; confirmation is pending.';
        });
      }
    }
  }

  void _onError(PaymentFailureResponse response) {
    if (mounted) {
      setState(() {
        _loading = false;
        _message = 'Payment was not completed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = VLinkLocalizations.of(context);
    return VScaffold(
      title: l10n.paymentTitle,
      showBack: true,
      children: [
        const VOverline('Payment summary', icon: Icons.receipt_long_outlined),
        const SizedBox(height: 8),
        VCard(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.totalBillLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              PriceText(widget.job.finalAmount ?? 0),
              const SizedBox(height: 6),
              Text(
                'Total payable · no surprise charges',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        if (widget.job.paymentStatus == PaymentStatus.paid) ...[
          const SizedBox(height: 12),
          VCard(
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 30,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Payment confirmed by VLink. No further payment is required.',
                  ),
                ),
              ],
            ),
          ),
        ] else if (widget.job.mechanicReportedCash != null && widget.job.customerDeclaredAmount == null) ...[
          const VSectionTitle('Cash check'),
          VCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Did you pay ${VLinkFormatters.inr(widget.job.mechanicReportedCash!)} in cash?', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text('Confirm the amount you actually paid. VLink will update the payment only after the server accepts the declaration.'),
                const SizedBox(height: 12),
                VButton(label: 'Confirm cash amount', icon: Icons.check_circle_outline, loading: _loading, onPressed: _declareCash),
              ],
            ),
          ),
        ] else ...[
          const VSectionTitle('Choose payment method'),
          VCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VButton(
                  label: l10n.payWithRazorpay,
                  icon: Icons.account_balance_wallet_outlined,
                  onPressed: _loading ? null : _startPayment,
                  loading: _loading,
                ),
                const SizedBox(height: 10),
                VButton(
                  label: l10n.payCash,
                  icon: Icons.payments_outlined,
                  kind: VButtonKind.outline,
                  onPressed: _loading ? null : _declareCash,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          VStatusChip(VStatus.info, label: 'Secure · server-confirmed payment'),
          const SizedBox(height: 8),
          Text(
            'Online payments are marked paid only after VLink verifies the server response. Cash remains pending until the mechanic confirms receipt.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (_message != null) ...[
            const SizedBox(height: 16),
            VCard(
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_message!)),
                ],
              ),
            ),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: LinearProgressIndicator(),
            ),
        ],
      ],
    );
  }
}
