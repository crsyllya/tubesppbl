import 'package:flutter/foundation.dart';
import '../models/event_model.dart';
import '../models/ticket_model.dart';
import '../services/db_helper.dart';

class EventProvider extends ChangeNotifier {
  final _db = DbHelper();

  List<EventModel> _approvedEvents = [];
  List<EventModel> _myEvents = [];
  List<TicketTypeModel> _ticketTypes = [];

  List<EventModel> get approvedEvents => _approvedEvents;
  List<EventModel> get myEvents => _myEvents;
  List<TicketTypeModel> get ticketTypes => _ticketTypes;

  String _genreFilter = 'All';
  String get genreFilter => _genreFilter;

  bool isLoading = false;

  // Visitor: load only approved events
  Future<void> loadApprovedEvents() async {
    isLoading = true;
    notifyListeners();
    _approvedEvents = await _db.getApprovedEvents();
    isLoading = false;
    notifyListeners();
  }

  // Organizer: load own events
  Future<void> loadMyEvents(int organizerId) async {
    isLoading = true;
    notifyListeners();
    _myEvents = await _db.getEventsByOrganizer(organizerId);
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadTicketTypes(int eventId) async {
    _ticketTypes = await _db.getTicketTypesByEvent(eventId);
    notifyListeners();
  }

  // Organizer: create new event (always pending)
  Future<int> createEvent(EventModel event) async {
    final id = await _db.insertEvent(event);
    await loadMyEvents(event.organizerId);
    return id;
  }

  Future<void> addTicketType(TicketTypeModel type) async {
    await _db.insertTicketType(type);
    await loadTicketTypes(type.eventId);
  }

  void setGenreFilter(String genre) {
    _genreFilter = genre;
    notifyListeners();
  }

  List<EventModel> get filteredApprovedEvents {
    if (_genreFilter == 'All') return _approvedEvents;
    return _approvedEvents
        .where((e) => e.genre.toLowerCase() == _genreFilter.toLowerCase())
        .toList();
  }

  List<EventModel> get myPendingEvents =>
      _myEvents.where((e) => e.status == 'pending').toList();

  List<EventModel> get myApprovedEvents =>
      _myEvents.where((e) => e.status == 'approved').toList();

  List<EventModel> get myRejectedEvents =>
      _myEvents.where((e) => e.status == 'rejected').toList();
}