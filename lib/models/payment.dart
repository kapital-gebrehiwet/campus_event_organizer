import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/firestore_helpers.dart';

enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
}

class Payment {
  final String id;
  final String eventId;
  final String userId;
  final double amount;
  final PaymentStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? transactionId;

  Payment({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.transactionId,
  });

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'userId': userId,
      'amount': amount,
      'status': status.toString(),
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'transactionId': transactionId,
    };
  }

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? '',
      eventId: json['eventId'] ?? '',
      userId: json['userId'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: PaymentStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => PaymentStatus.pending,
      ),
      createdAt: FirestoreHelpers.parseDate(json['createdAt']),
      completedAt: json['completedAt'] != null
          ? FirestoreHelpers.timestampToDateTime(json['completedAt'])
          : null,
      transactionId: json['transactionId'],
    );
  }
}


