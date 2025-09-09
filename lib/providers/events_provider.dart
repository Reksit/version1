import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';

class EventsNotifier extends StateNotifier<EventsState> {
  EventsNotifier() : super(EventsState.initial());
  
  final ApiService _apiService = ApiService();
  
  Future<void> loadEvents() async {
    try {
      state = state.copyWith(loading: true);
      final events = await _apiService.getApprovedEvents();
      state = state.copyWith(
        events: events.map((e) => Event.fromJson(e)).toList(),
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> createEvent(EventRequest eventData) async {
    try {
      state = state.copyWith(creating: true);
      await _apiService.createEvent(eventData.toJson());
      await loadEvents(); // Refresh events
      state = state.copyWith(creating: false);
    } catch (e) {
      state = state.copyWith(
        creating: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> updateEventAttendance(String eventId, bool attending) async {
    try {
      await _apiService.updateEventAttendance(eventId, attending);
      await loadEvents(); // Refresh events
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> deleteEvent(String eventId) async {
    try {
      await _apiService.deleteEvent(eventId);
      final updatedEvents = state.events.where((e) => e.id != eventId).toList();
      state = state.copyWith(events: updatedEvents);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  void filterEvents(String query, String? type, String? status) {
    final filtered = state.events.where((event) {
      final matchesQuery = query.isEmpty ||
          event.title.toLowerCase().contains(query.toLowerCase()) ||
          event.description.toLowerCase().contains(query.toLowerCase());
      
      final matchesType = type == null || type.isEmpty || event.type == type;
      
      final matchesStatus = status == null || status.isEmpty || 
          (status == 'upcoming' && event.isUpcoming) ||
          (status == 'ongoing' && event.isOngoing) ||
          (status == 'completed' && event.isCompleted);
      
      return matchesQuery && matchesType && matchesStatus;
    }).toList();
    
    state = state.copyWith(filteredEvents: filtered);
  }
}

class EventsState {
  final List<Event> events;
  final List<Event> filteredEvents;
  final bool loading;
  final bool creating;
  final String? error;
  
  EventsState({
    required this.events,
    required this.filteredEvents,
    required this.loading,
    required this.creating,
    this.error,
  });
  
  EventsState.initial()
      : events = [],
        filteredEvents = [],
        loading = false,
        creating = false,
        error = null;
  
  EventsState copyWith({
    List<Event>? events,
    List<Event>? filteredEvents,
    bool? loading,
    bool? creating,
    String? error,
  }) {
    return EventsState(
      events: events ?? this.events,
      filteredEvents: filteredEvents ?? this.filteredEvents,
      loading: loading ?? this.loading,
      creating: creating ?? this.creating,
      error: error ?? this.error,
    );
  }
}

final eventsProvider = StateNotifierProvider<EventsNotifier, EventsState>((ref) {
  return EventsNotifier();
});