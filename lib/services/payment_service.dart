import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment.dart';

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> processPayment({
    required String eventId,
    required String userId,
    required double amount,
  }) async {
    try {
      // Simulate payment processing delay
      await Future.delayed(const Duration(seconds: 1));

      final payment = Payment(
        id: _firestore.collection('payments').doc().id,
        eventId: eventId,
        userId: userId,
        amount: amount,
        status: PaymentStatus.completed,
        createdAt: DateTime.now(),
        completedAt: DateTime.now(),
        transactionId: 'TXN${DateTime.now().millisecondsSinceEpoch}',
      );

      await _firestore
          .collection('payments')
          .doc(payment.id)
          .set(payment.toJson());

      return true;
    } catch (e) {
      return false;
    }
  }

  // Stream of payments for a user (real-time updates)
  Stream<List<Payment>> getPaymentsForUserStream(String userId) {
    return _firestore
        .collection('payments')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Payment.fromJson({
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                }))
            .toList());
  }

  Future<List<Payment>> getPaymentsForUser(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('payments')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Payment.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Payment>> getPaymentsForEvent(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('payments')
          .where('eventId', isEqualTo: eventId)
          .get();

      return snapshot.docs
          .map((doc) => Payment.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<double> getTotalRevenueForEvent(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('payments')
          .where('eventId', isEqualTo: eventId)
          .where('status', isEqualTo: PaymentStatus.completed.toString())
          .get();

      double total = 0.0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        total += (data['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      return 0.0;
    }
  }
}
