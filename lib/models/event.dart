import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/firestore_helpers.dart';

enum EventStatus {
  upcoming,
  ongoing,
  completed,
  cancelled,
}

class Event {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final String location;
  final double playerFee;
  final double audienceFee;
  final int maxPlayers;
  final int maxAudience;
  final EventStatus status;
  final String adminId;
  final String adminName;
  final DateTime createdAt;
  final String? imageUrl; // Event image URL from Firebase Storage

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.location,
    required this.playerFee,
    required this.audienceFee,
    required this.maxPlayers,
    required this.maxAudience,
    required this.status,
    required this.adminId,
    required this.adminName,
    required this.createdAt,
    this.imageUrl,
  });

  String get formattedDate {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }

  String get formattedTime {
    return DateFormat('hh:mm a').format(dateTime);
  }

  String get formattedDateTime {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'location': location,
      'playerFee': playerFee,
      'audienceFee': audienceFee,
      'maxPlayers': maxPlayers,
      'maxAudience': maxAudience,
      'status': status.toString(),
      'adminId': adminId,
      'adminName': adminName,
      'createdAt': Timestamp.fromDate(createdAt),
      'imageUrl': imageUrl,
    };
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dateTime: FirestoreHelpers.parseDate(json['dateTime']),
      location: json['location'] ?? '',
      playerFee: (json['playerFee'] as num?)?.toDouble() ?? 0.0,
      audienceFee: (json['audienceFee'] as num?)?.toDouble() ?? 0.0,
      maxPlayers: json['maxPlayers'] ?? 0,
      maxAudience: json['maxAudience'] ?? 0,
      status: EventStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => EventStatus.upcoming,
      ),
      adminId: json['adminId'] ?? '',
      adminName: json['adminName'] ?? '',
      createdAt: FirestoreHelpers.parseDate(json['createdAt']),
      imageUrl: json['imageUrl'],
    );
  }

  Event copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dateTime,
    String? location,
    double? playerFee,
    double? audienceFee,
    int? maxPlayers,
    int? maxAudience,
    EventStatus? status,
    String? adminId,
    String? adminName,
    DateTime? createdAt,
    String? imageUrl,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      playerFee: playerFee ?? this.playerFee,
      audienceFee: audienceFee ?? this.audienceFee,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      maxAudience: maxAudience ?? this.maxAudience,
      status: status ?? this.status,
      adminId: adminId ?? this.adminId,
      adminName: adminName ?? this.adminName,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}


