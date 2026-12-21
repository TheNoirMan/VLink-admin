import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vlink_core/vlink_core.dart';

class PaymentRepository {
  PaymentRepository(this.client);
  final SupabaseClient client;

  Future<PaymentOrder> createOrder({required String jobId}) async {
    final response = await client.functions.invoke(
      'create-payment-order',
      body: {'job_id': jobId},
    );
    if (response.status < 200 || response.status >= 300)
      throw StateError('payment_order_failed');
    return PaymentOrder.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> verifyPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    final response = await client.functions.invoke(
      'verify-payment',
      body: {
        'razorpay_order_id': orderId,
        'razorpay_payment_id': paymentId,
        'razorpay_signature': signature,
      },
    );
    if (response.status < 200 || response.status >= 300)
      throw StateError('payment_verification_failed');
  }

  Future<void> declareCash({
    required String jobId,
    required double amount,
  }) async {
    await client.rpc<dynamic>(
      'customer_declare_cash',
      params: {'p_job_id': jobId, 'p_amount': amount},
    );
  }
}
