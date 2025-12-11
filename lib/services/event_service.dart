import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';
import '../models/event_registration.dart';
import '../models/user.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of all events (real-time updates)
  Stream<List<Event>> getAllEventsStream() {
    return _firestore
        .collection('events')
        .orderBy('dateTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Event.fromJson({
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                }))
            .toList());
  }

  Future<List<Event>> getAllEvents() async {
    try {
      final snapshot = await _firestore
          .collection('events')
          .orderBy('dateTime')
          .get();

      return snapshot.docs
          .map((doc) => Event.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Event>> getUpcomingEvents() async {
    try {
      final now = DateTime.now();
      final snapshot = await _firestore
          .collection('events')
          .where('status', isEqualTo: EventStatus.upcoming.toString())
          .where('dateTime', isGreaterThan: Timestamp.fromDate(now))
          .orderBy('dateTime')
          .get();

      return snapshot.docs
          .map((doc) => Event.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<Event?> getEventById(String eventId) async {
    try {
      final doc = await _firestore.collection('events').doc(eventId).get();
      if (doc.exists) {
        return Event.fromJson({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> createEvent(Event event) async {
    try {
      await _firestore.collection('events').doc(event.id).set(event.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEvent(Event event) async {
    try {
      await _firestore
          .collection('events')
          .doc(event.id)
          .update(event.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteEvent(String eventId) async {
    try {
      // Delete event
      await _firestore.collection('events').doc(eventId).delete();

      // Delete all registrations for this event
      final registrationsSnapshot = await _firestore
          .collection('event_registrations')
          .where('eventId', isEqualTo: eventId)
          .get();

      final batch = _firestore.batch();
      for (var doc in registrationsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      return true;
    } catch (e) {
      return false;
    }
  }

  // Stream of registrations for an event
  Stream<List<EventRegistration>> getRegistrationsForEventStream(
      String eventId) {
    return _firestore
        .collection('event_registrations')
        .where('eventId', isEqualTo: eventId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventRegistration.fromJson({
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                }))
            .toList());
  }

  Future<List<EventRegistration>> getRegistrationsForEvent(
      String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('event_registrations')
          .where('eventId', isEqualTo: eventId)
          .get();

      return snapshot.docs
          .map((doc) => EventRegistration.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<EventRegistration>> getRegistrationsForUser(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('event_registrations')
          .where('userId', isEqualTo: userId)
          .get();

      final registrations = snapshot.docs
          .map((doc) => EventRegistration.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();

      // Load event details for each registration
      final updatedRegistrations = <EventRegistration>[];
      for (var reg in registrations) {
        try {
          final eventDoc =
              await _firestore.collection('events').doc(reg.eventId).get();
          if (eventDoc.exists) {
            final event = Event.fromJson({
              'id': eventDoc.id,
              ...eventDoc.data() as Map<String, dynamic>,
            });
            updatedRegistrations.add(EventRegistration(
              id: reg.id,
              eventId: reg.eventId,
              userId: reg.userId,
              userName: reg.userName,
              role: reg.role,
              amountPaid: reg.amountPaid,
              registeredAt: reg.registeredAt,
              event: event,
            ));
          } else {
            updatedRegistrations.add(reg);
          }
        } catch (e) {
          updatedRegistrations.add(reg);
        }
      }

      return updatedRegistrations;
    } catch (e) {
      return [];
    }
  }

  Future<bool> registerForEvent({
    required String eventId,
    required String userId,
    required String userName,
    required StudentRole role,
    required double amountPaid,
  }) async {
    try {
      // Check if user already registered
      final existingReg = await _firestore
          .collection('event_registrations')
          .where('eventId', isEqualTo: eventId)
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (existingReg.docs.isNotEmpty) {
        return false; // Already registered
      }

      // Create registration
      final registration = EventRegistration(
        id: _firestore.collection('event_registrations').doc().id,
        eventId: eventId,
        userId: userId,
        userName: userName,
        role: role,
        amountPaid: amountPaid,
        registeredAt: DateTime.now(),
      );

      await _firestore
          .collection('event_registrations')
          .doc(registration.id)
          .set(registration.toJson());

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> cancelRegistration(String registrationId) async {
    try {
      await _firestore
          .collection('event_registrations')
          .doc(registrationId)
          .delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<int> getPlayerCount(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('event_registrations')
          .where('eventId', isEqualTo: eventId)
          .where('role', isEqualTo: StudentRole.player.toString())
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  Future<int> getAudienceCount(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('event_registrations')
          .where('eventId', isEqualTo: eventId)
          .where('role', isEqualTo: StudentRole.audience.toString())
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }
}
