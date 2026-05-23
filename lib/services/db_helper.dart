import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/event_model.dart';
import '../models/ticket_model.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'eventeast.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'visitor',
        joined_at TEXT,
        is_banned INTEGER DEFAULT 0
      )
    ''');

    // Events table
    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        genre TEXT,
        venue TEXT,
        address TEXT,
        date TEXT,
        start_time TEXT,
        end_time TEXT,
        capacity INTEGER DEFAULT 0,
        organizer_id INTEGER NOT NULL,
        organizer_name TEXT,
        status TEXT NOT NULL DEFAULT 'pending',
        banner_path TEXT,
        created_at TEXT,
        FOREIGN KEY (organizer_id) REFERENCES users(id)
      )
    ''');

    // Ticket types table
    await db.execute('''
      CREATE TABLE ticket_types (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        quota INTEGER NOT NULL,
        sold INTEGER DEFAULT 0,
        min_buy INTEGER DEFAULT 1,
        max_buy INTEGER DEFAULT 5,
        FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE
      )
    ''');

    // Tickets (purchases) table
    await db.execute('''
      CREATE TABLE tickets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        event_title TEXT,
        event_date TEXT,
        event_venue TEXT,
        ticket_type TEXT,
        gate TEXT DEFAULT 'Gate A',
        quantity INTEGER DEFAULT 1,
        unit_price REAL DEFAULT 0,
        service_fee REAL DEFAULT 15000,
        tax REAL DEFAULT 0,
        total_price REAL NOT NULL,
        order_code TEXT UNIQUE,
        status TEXT DEFAULT 'valid',
        purchased_at TEXT,
        FOREIGN KEY (event_id) REFERENCES events(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Seed default admin account
    await db.insert('users', {
      'name': 'Admin EventEast',
      'email': 'admin@eventeast.com',
      'password': 'admin123',
      'role': 'admin',
      'joined_at': DateTime.now().toIso8601String(),
      'is_banned': 0,
    });

    // Seed sample organizer
    final orgId = await db.insert('users', {
      'name': 'SoundWave Prod',
      'email': 'soundwave@gmail.com',
      'password': 'organizer123',
      'role': 'organizer',
      'joined_at': DateTime.now().toIso8601String(),
      'is_banned': 0,
    });

    // Seed sample visitor
    await db.insert('users', {
      'name': 'James Miller',
      'email': 'miller@gmail.com',
      'password': 'visitor123',
      'role': 'visitor',
      'joined_at': DateTime.now().toIso8601String(),
      'is_banned': 0,
    });

    // Seed sample events
    final now = DateTime.now().toIso8601String();
    await db.insert('events', {
      'title': 'Bandung Jazz Festival 2026',
      'description': 'Nikmati malam penuh irama jazz bersama musisi terbaik Indonesia.',
      'genre': 'Jazz',
      'venue': 'Telkom University',
      'address': 'Bandung, Jawa Barat',
      'date': '22 Juni 2026',
      'start_time': '19:00',
      'end_time': '23:00',
      'capacity': 2000,
      'organizer_id': orgId,
      'organizer_name': 'SoundWave Prod',
      'status': 'approved',
      'created_at': now,
    });

    await db.insert('events', {
      'title': 'Bandung Rock Fest',
      'description': 'Festival rock terbesar di Bandung.',
      'genre': 'Rock',
      'venue': 'GWK Cultural Park',
      'address': 'Bandung Barat',
      'date': '23 April 2026',
      'start_time': '17:00',
      'end_time': '22:00',
      'capacity': 2000,
      'organizer_id': orgId,
      'organizer_name': 'Rock Bandung Co.',
      'status': 'pending',
      'created_at': now,
    });

    await db.insert('events', {
      'title': 'Electronic Nights DJ',
      'description': 'Pesta elektronik sepanjang malam.',
      'genre': 'DJ/EDM',
      'venue': 'Sabuga Bandung',
      'address': 'Bandung Tengah',
      'date': '2 Juni 2026',
      'start_time': '21:00',
      'end_time': '03:00',
      'capacity': 2000,
      'organizer_id': orgId,
      'organizer_name': 'BeatMakers',
      'status': 'approved',
      'created_at': now,
    });
  }

  // ── USERS ────────────────────────────────────────────────────────────────

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return db.insert('users', user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final res =
        await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final res = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await database;
    final res = await db.query('users', orderBy: 'joined_at DESC');
    return res.map(UserModel.fromMap).toList();
  }

  Future<List<UserModel>> getUsersByRole(String role) async {
    final db = await database;
    final res = await db
        .query('users', where: 'role = ?', whereArgs: [role], orderBy: 'name ASC');
    return res.map(UserModel.fromMap).toList();
  }

  Future<int> updateUserBanStatus(int userId, bool isBanned) async {
    final db = await database;
    return db.update('users', {'is_banned': isBanned ? 1 : 0},
        where: 'id = ?', whereArgs: [userId]);
  }

  Future<int> getTotalUsers() async {
    final db = await database;
    final res =
        await db.rawQuery('SELECT COUNT(*) as cnt FROM users WHERE role != "admin"');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getTotalVisitors() async {
    final db = await database;
    final res = await db
        .rawQuery('SELECT COUNT(*) as cnt FROM users WHERE role = "visitor"');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getTotalOrganizers() async {
    final db = await database;
    final res = await db
        .rawQuery('SELECT COUNT(*) as cnt FROM users WHERE role = "organizer"');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getTotalBanned() async {
    final db = await database;
    final res = await db
        .rawQuery('SELECT COUNT(*) as cnt FROM users WHERE is_banned = 1');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  // ── EVENTS ───────────────────────────────────────────────────────────────

  Future<int> insertEvent(EventModel event) async {
    final db = await database;
    return db.insert('events', event.toMap());
  }

  Future<List<EventModel>> getAllEvents() async {
    final db = await database;
    final res = await db.query('events', orderBy: 'created_at DESC');
    return res.map(EventModel.fromMap).toList();
  }

  Future<List<EventModel>> getEventsByStatus(String status) async {
    final db = await database;
    final res = await db.query('events',
        where: 'status = ?',
        whereArgs: [status],
        orderBy: 'created_at DESC');
    return res.map(EventModel.fromMap).toList();
  }

  Future<List<EventModel>> getEventsByOrganizer(int organizerId) async {
    final db = await database;
    final res = await db.query('events',
        where: 'organizer_id = ?',
        whereArgs: [organizerId],
        orderBy: 'created_at DESC');
    return res.map(EventModel.fromMap).toList();
  }

  Future<List<EventModel>> getApprovedEvents() async =>
      getEventsByStatus('approved');

  Future<List<EventModel>> getPendingEvents() async =>
      getEventsByStatus('pending');

  Future<int> updateEventStatus(int eventId, String status) async {
    final db = await database;
    return db.update('events', {'status': status},
        where: 'id = ?', whereArgs: [eventId]);
  }

  Future<int> updateEvent(EventModel event) async {
    final db = await database;
    return db.update('events', event.toMap(),
        where: 'id = ?', whereArgs: [event.id]);
  }

  Future<int> deleteEvent(int eventId) async {
    final db = await database;
    return db.delete('events', where: 'id = ?', whereArgs: [eventId]);
  }

  Future<int> getTotalEvents() async {
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) as cnt FROM events');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getEventCountByStatus(String status) async {
    final db = await database;
    final res = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM events WHERE status = ?', [status]);
    return Sqflite.firstIntValue(res) ?? 0;
  }

  // ── TICKET TYPES ─────────────────────────────────────────────────────────

  Future<int> insertTicketType(TicketTypeModel type) async {
    final db = await database;
    return db.insert('ticket_types', type.toMap());
  }

  Future<List<TicketTypeModel>> getTicketTypesByEvent(int eventId) async {
    final db = await database;
    final res = await db.query('ticket_types',
        where: 'event_id = ?', whereArgs: [eventId]);
    return res.map(TicketTypeModel.fromMap).toList();
  }

  Future<void> updateTicketTypeSold(int typeId, int addQty) async {
    final db = await database;
    await db.rawUpdate(
        'UPDATE ticket_types SET sold = sold + ? WHERE id = ?',
        [addQty, typeId]);
  }

  // ── TICKETS (PURCHASES) ──────────────────────────────────────────────────

  Future<int> insertTicket(TicketModel ticket) async {
    final db = await database;
    return db.insert('tickets', ticket.toMap());
  }

  Future<List<TicketModel>> getTicketsByUser(int userId) async {
    final db = await database;
    final res = await db.query('tickets',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'purchased_at DESC');
    return res.map(TicketModel.fromMap).toList();
  }

  Future<List<TicketModel>> getTicketsByEvent(int eventId) async {
    final db = await database;
    final res = await db.query('tickets',
        where: 'event_id = ?', whereArgs: [eventId]);
    return res.map(TicketModel.fromMap).toList();
  }

  Future<int> getTotalTicketsSold() async {
    final db = await database;
    final res = await db
        .rawQuery('SELECT COALESCE(SUM(quantity), 0) as total FROM tickets');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<double> getTotalRevenue() async {
    final db = await database;
    final res = await db
        .rawQuery('SELECT COALESCE(SUM(total_price), 0) as total FROM tickets');
    final row = res.first;
    return (row['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getRevenueByEvent(int eventId) async {
    final db = await database;
    final res = await db.rawQuery(
        'SELECT COALESCE(SUM(total_price), 0) as total FROM tickets WHERE event_id = ?',
        [eventId]);
    return ((res.first['total'] as num?)?.toDouble()) ?? 0.0;
  }

  // ── AUTH HELPER ──────────────────────────────────────────────────────────

  Future<UserModel?> login(String email, String password) async {
    final db = await database;
    final res = await db.query('users',
        where: 'email = ? AND password = ? AND is_banned = 0',
        whereArgs: [email, password]);
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final res =
        await db.query('users', where: 'email = ?', whereArgs: [email]);
    return res.isNotEmpty;
  }
}