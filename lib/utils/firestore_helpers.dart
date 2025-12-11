import 'package:cloud_firestore/cloud_firestore.dart';

// Helper functions to convert between Firestore Timestamp and DateTime
class FirestoreHelpers {
  // Convert Firestore Timestamp to DateTime
  static DateTime? timestampToDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  // Convert DateTime to Firestore Timestamp
  static dynamic dateTimeToTimestamp(DateTime? dateTime) {
    if (dateTime == null) return null;
    return Timestamp.fromDate(dateTime);
  }

  // Parse date from Firestore (handles both Timestamp and String)
  static DateTime parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String) {
      return DateTime.parse(value);
    }
    throw FormatException('Invalid date format: $value');
  }
}


