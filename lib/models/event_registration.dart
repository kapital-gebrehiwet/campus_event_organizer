import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/firestore_helpers.dart';
import 'event.dart';
import 'user.dart';

class EventRegistration {
  final String id;
  final String eventId;
  final String userId;
  final String userName;
  final StudentRole role; // player or audience
  final double amountPaid;
  final DateTime registeredAt;
  final Event? event; // Optional event details

  EventRegistration({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.userName,
    required this.role,
    required this.amountPaid,
    required this.registeredAt,
    this.event,
  });

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'userId': userId,
      'userName': userName,
      'role': role.toString(),
      'amountPaid': amountPaid,
      'registeredAt': Timestamp.fromDate(registeredAt),
    };
  }

  factory EventRegistration.fromJson(Map<String, dynamic> json) {
    return EventRegistration(
      id: json['id'] ?? '',
      eventId: json['eventId'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      role: StudentRole.values.firstWhere(
        (e) => e.toString() == json['role'],
        orElse: () => StudentRole.audience,
      ),
      amountPaid: (json['amountPaid'] as num?)?.toDouble() ?? 0.0,
      registeredAt: FirestoreHelpers.parseDate(json['registeredAt']),
      event: json['event'] != null ? Event.fromJson(json['event']) : null,
    );
  }
}


