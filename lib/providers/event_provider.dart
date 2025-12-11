import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../models/event_registration.dart';
import '../models/user.dart';
import '../services/event_service.dart';

class EventProvider with ChangeNotifier {
  final EventService _eventService = EventService();
  List<Event> _events = [];
  List<EventRegistration> _myRegistrations = [];
  bool _isLoading = false;

  List<Event> get events => _events;
  List<Event> get upcomingEvents => _events
      .where((e) => e.status == EventStatus.upcoming && e.dateTime.isAfter(DateTime.now()))
      .toList();
  List<EventRegistration> get myRegistrations => _myRegistrations;
  bool get isLoading => _isLoading;

  EventProvider() {
    loadEvents();
  }

  Future<void> loadEvents() async {
    _isLoading = true;
    notifyListeners();

    try {
      _events = await _eventService.getAllEvents();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyRegistrations(String userId) async {
    try {
      _myRegistrations = await _eventService.getRegistrationsForUser(userId);
      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }

  Future<bool> createEvent(Event event) async {
    try {
      final success = await _eventService.createEvent(event);
      if (success) {
        await loadEvents();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEvent(Event event) async {
    try {
      final success = await _eventService.updateEvent(event);
      if (success) {
        await loadEvents();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteEvent(String eventId) async {
    try {
      final success = await _eventService.deleteEvent(eventId);
      if (success) {
        await loadEvents();
      }
      return success;
    } catch (e) {
      return false;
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
      final success = await _eventService.registerForEvent(
        eventId: eventId,
        userId: userId,
        userName: userName,
        role: role,
        amountPaid: amountPaid,
      );
      if (success) {
        await loadMyRegistrations(userId);
        await loadEvents();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<List<EventRegistration>> getEventRegistrations(String eventId) async {
    return await _eventService.getRegistrationsForEvent(eventId);
  }

  Stream<List<EventRegistration>> getEventRegistrationsStream(String eventId) {
    return _eventService.getRegistrationsForEventStream(eventId);
  }

  Future<int> getPlayerCount(String eventId) async {
    return await _eventService.getPlayerCount(eventId);
  }

  Future<int> getAudienceCount(String eventId) async {
    return await _eventService.getAudienceCount(eventId);
  }
}

