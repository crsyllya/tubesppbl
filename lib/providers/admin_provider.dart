import 'package:flutter/foundation.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';
import '../services/db_helper.dart';

class AdminProvider extends ChangeNotifier {
  final _db = DbHelper();

  // Dashboard stats
  int totalUsers    = 0;
  int totalEvents   = 0;
  int pendingEvents = 0;
  int approvedEvents= 0;
  int rejectedEvents= 0;
  int totalVisitors = 0;
  int totalOrganizers = 0;
  int totalBanned   = 0;
  double totalRevenue = 0;
  int totalTicketsSold = 0;

  // Event verification list
  List<EventModel> _pendingList = [];
  List<EventModel> get pendingList => _pendingList;

  // All events (for Events tab)
  List<EventModel> _allEvents = [];
  List<EventModel> get allEvents => _allEvents;

  // All users (for Users tab)
  List<UserModel> _allUsers = [];
  List<UserModel> get allUsers => _allUsers;

  bool isLoading = false;

  Future<void> loadDashboard() async {
    isLoading = true;
    notifyListeners();

    totalUsers      = await _db.getTotalUsers();
    totalVisitors   = await _db.getTotalVisitors();
    totalOrganizers = await _db.getTotalOrganizers();
    totalBanned     = await _db.getTotalBanned();
    totalEvents     = await _db.getTotalEvents();
    pendingEvents   = await _db.getEventCountByStatus('pending');
    approvedEvents  = await _db.getEventCountByStatus('approved');
    rejectedEvents  = await _db.getEventCountByStatus('rejected');
    totalRevenue    = await _db.getTotalRevenue();
    totalTicketsSold= await _db.getTotalTicketsSold();

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadPendingEvents() async {
    isLoading = true;
    notifyListeners();
    _pendingList = await _db.getPendingEvents();
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadAllEvents() async {
    isLoading = true;
    notifyListeners();
    _allEvents = await _db.getAllEvents();
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadAllUsers() async {
    isLoading = true;
    notifyListeners();
    _allUsers = await _db.getAllUsers();
    isLoading = false;
    notifyListeners();
  }

  Future<void> approveEvent(int eventId) async {
    await _db.updateEventStatus(eventId, 'approved');
    _pendingList.removeWhere((e) => e.id == eventId);
    pendingEvents   = (_pendingList.length);
    approvedEvents += 1;
    notifyListeners();
  }

  Future<void> rejectEvent(int eventId) async {
    await _db.updateEventStatus(eventId, 'rejected');
    _pendingList.removeWhere((e) => e.id == eventId);
    pendingEvents   = (_pendingList.length);
    rejectedEvents += 1;
    notifyListeners();
  }

  Future<void> toggleBanUser(int userId, bool isBanned) async {
    await _db.updateUserBanStatus(userId, isBanned);
    final idx = _allUsers.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      _allUsers[idx] = _allUsers[idx].copyWith(isBanned: isBanned);
    }
    totalBanned = await _db.getTotalBanned();
    notifyListeners();
  }

  List<UserModel> get visitorUsers =>
      _allUsers.where((u) => u.role == 'visitor').toList();

  List<UserModel> get organizerUsers =>
      _allUsers.where((u) => u.role == 'organizer').toList();

  List<UserModel> get bannedUsers =>
      _allUsers.where((u) => u.isBanned).toList();
}