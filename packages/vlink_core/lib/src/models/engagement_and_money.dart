
/// Chat message matching `public.messages`.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.jobId,
    required this.senderId,
    required this.body,
    required this.createdAt,
    this.readAt,
  });

  final int id;
  final String jobId;
  final String senderId;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: (json['id'] as num).toInt(),
      jobId: json['job_id'] as String,
      senderId: json['sender_id'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: json['read_at'] is String
          ? DateTime.tryParse(json['read_at'] as String)
          : null,
    );
  }
}

/// Notification row matching `public.notifications`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    this.body,
    this.data = const {},
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final String userId;
  final String title;
  final String? body;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return AppNotification(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      body: json['body'] as String?,
      data: rawData is Map<String, dynamic> ? rawData : const {},
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: json['read_at'] is String
          ? DateTime.tryParse(json['read_at'] as String)
          : null,
    );
  }
}

/// Customer review matching `public.reviews`.
class ReviewItem {
  const ReviewItem({
    required this.id,
    required this.jobId,
    required this.customerId,
    required this.mechanicId,
    required this.rating,
    this.comment,
    this.mechanicReply,
    this.repliedAt,
    this.hidden = false,
    required this.createdAt,
  });

  final String id;
  final String jobId;
  final String customerId;
  final String mechanicId;
  final int rating;
  final String? comment;
  final String? mechanicReply;
  final DateTime? repliedAt;
  final bool hidden;
  final DateTime createdAt;

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    return ReviewItem(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      customerId: json['customer_id'] as String,
      mechanicId: json['mechanic_id'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      mechanicReply: json['mechanic_reply'] as String?,
      repliedAt: json['replied_at'] is String
          ? DateTime.tryParse(json['replied_at'] as String)
          : null,
      hidden: (json['hidden'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

/// Ledger entry matching `public.earnings_ledger`.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.mechanicId,
    this.jobId,
    required this.entryType,
    required this.grossAmount,
    required this.commissionAmount,
    required this.netAmount,
    this.note,
    required this.createdAt,
  });

  final int id;
  final String mechanicId;
  final String? jobId;
  final String entryType;
  final double grossAmount;
  final double commissionAmount;
  final double netAmount;
  final String? note;
  final DateTime createdAt;

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      id: (json['id'] as num).toInt(),
      mechanicId: json['mechanic_id'] as String,
      jobId: json['job_id'] as String?,
      entryType: json['entry_type'] as String,
      grossAmount: (json['gross_amount'] as num).toDouble(),
      commissionAmount: (json['commission_amount'] as num).toDouble(),
      netAmount: (json['net_amount'] as num).toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

/// Payout record matching `public.payouts`.
class PayoutRecord {
  const PayoutRecord({
    required this.id,
    required this.mechanicId,
    required this.amount,
    required this.status,
    this.reference,
    this.failureReason,
    this.scheduledFor,
    this.paidAt,
    required this.createdAt,
  });

  final String id;
  final String mechanicId;
  final double amount;
  final PayoutStatus status;
  final String? reference;
  final String? failureReason;
  final String? scheduledFor;
  final DateTime? paidAt;
  final DateTime createdAt;

  factory PayoutRecord.fromJson(Map<String, dynamic> json) {
    return PayoutRecord(
      id: json['id'] as String,
      mechanicId: json['mechanic_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: PayoutStatus.fromWire(json['status'] as String?),
      reference: json['reference'] as String?,
      failureReason: json['failure_reason'] as String?,
      scheduledFor: json['scheduled_for'] as String?,
      paidAt: json['paid_at'] is String
          ? DateTime.tryParse(json['paid_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

enum PayoutStatus {
  pending('pending'),
  approved('approved'),
  paid('paid'),
  failed('failed');

  const PayoutStatus(this.wireValue);
  final String wireValue;

  static PayoutStatus fromWire(String? value) => PayoutStatus.values.firstWhere(
    (e) => e.wireValue == value,
    orElse: () => PayoutStatus.pending,
  );
}

/// Razorpay order response from Edge Function `create-payment-order`.
class PaymentOrder {
  const PaymentOrder({
    required this.orderId,
    required this.amountPaise,
    required this.currency,
    required this.keyId,
    this.jobId,
    this.feeDueId,
  });

  final String orderId;
  final int amountPaise;
  final String currency;
  final String keyId;
  final String? jobId;
  final String? feeDueId;

  factory PaymentOrder.fromJson(Map<String, dynamic> json) {
    return PaymentOrder(
      orderId: json['order_id'] as String,
      amountPaise: ((json['amount_paise'] ?? json['amount']) as num).toInt(),
      currency: (json['currency'] as String?) ?? 'INR',
      keyId: json['key_id'] as String,
      jobId: json['job_id'] as String?,
      feeDueId: json['fee_due_id'] as String?,
    );
  }
}

/// Payment flag matching `public.payment_flags` (admin).
class PaymentFlag {
  const PaymentFlag({
    required this.id,
    required this.jobId,
    required this.flagType,
    this.details = const {},
    this.resolved = false,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String jobId;
  final String flagType;
  final Map<String, dynamic> details;
  final bool resolved;
  final String? note;
  final DateTime createdAt;

  factory PaymentFlag.fromJson(Map<String, dynamic> json) {
    final d = json['details'];
    return PaymentFlag(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      flagType: json['flag_type'] as String,
      details: d is Map<String, dynamic> ? d : const {},
      resolved: (json['resolved'] as bool?) ?? false,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

/// Audit log row matching `public.admin_actions`.
class AdminActionLog {
  const AdminActionLog({
    required this.id,
    required this.adminId,
    required this.action,
    required this.targetType,
    required this.targetId,
    this.details = const {},
    required this.createdAt,
  });

  final int id;
  final String adminId;
  final String action;
  final String targetType;
  final String targetId;
  final Map<String, dynamic> details;
  final DateTime createdAt;

  factory AdminActionLog.fromJson(Map<String, dynamic> json) {
    final d = json['details'];
    return AdminActionLog(
      id: (json['id'] as num).toInt(),
      adminId: json['admin_id'] as String,
      action: json['action'] as String,
      targetType: json['target_type'] as String,
      targetId: json['target_id'] as String,
      details: d is Map<String, dynamic> ? d : const {},
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
