import 'package:vlink_core/src/models/enums.dart';

/// Lightweight reference to the user's open job used on cold start and resume.
class ActiveJobRef {
  const ActiveJobRef({
    required this.id,
    required this.status,
    required this.paymentStatus,
    this.requiresQuote = false,
    this.agreedPrice,
    this.finalAmount,
  });

  final String id;
  final JobStatus status;
  final PaymentStatus paymentStatus;
  final bool requiresQuote;
  final double? agreedPrice;
  final double? finalAmount;

  factory ActiveJobRef.fromJson(Map<String, dynamic> json) {
    return ActiveJobRef(
      id: json['id'] as String,
      status: JobStatus.fromWire(json['status'] as String?),
      paymentStatus: PaymentStatus.fromWire(json['payment_status'] as String?),
      requiresQuote: (json['requires_quote'] as bool?) ?? false,
      agreedPrice: (json['agreed_price'] as num?)?.toDouble(),
      finalAmount: (json['final_amount'] as num?)?.toDouble(),
    );
  }
}

/// Open cancellation fee row from `public.customer_fees_due`.
class OpenFeeDue {
  const OpenFeeDue({
    required this.id,
    required this.jobId,
    required this.amount,
    required this.status,
  });

  final String id;
  final String jobId;
  final double amount;
  final String status;

  factory OpenFeeDue.fromJson(Map<String, dynamic> json) {
    return OpenFeeDue(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: (json['status'] as String?) ?? 'open',
    );
  }
}
