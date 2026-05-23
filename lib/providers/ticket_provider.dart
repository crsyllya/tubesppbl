import 'package:flutter/foundation.dart';
import '../models/ticket_model.dart';
import '../services/db_helper.dart';

class TicketProvider extends ChangeNotifier {
  final _db = DbHelper();

  List<TicketModel> _myTickets = [];
  List<TicketModel> get myTickets => _myTickets;

  TicketModel? lastPurchased;
  bool isLoading = false;

  Future<void> loadMyTickets(int userId) async {
    isLoading = true;
    notifyListeners();
    _myTickets = await _db.getTicketsByUser(userId);
    isLoading = false;
    notifyListeners();
  }

  Future<TicketModel?> purchaseTicket({
    required int eventId,
    required int userId,
    required String eventTitle,
    required String eventDate,
    required String eventVenue,
    required String ticketType,
    required int quantity,
    required double unitPrice,
  }) async {
    const serviceFee = 15000.0;
    final subtotal = unitPrice * quantity;
    final tax = subtotal * 0.11;
    final total = subtotal + serviceFee + tax;

    final orderCode =
        'EE-${DateTime.now().year}-${eventTitle.substring(0, 2).toUpperCase()}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final ticket = TicketModel(
      eventId: eventId,
      userId: userId,
      eventTitle: eventTitle,
      eventDate: eventDate,
      eventVenue: eventVenue,
      ticketType: ticketType,
      quantity: quantity,
      unitPrice: unitPrice,
      serviceFee: serviceFee,
      tax: tax,
      totalPrice: total,
      orderCode: orderCode,
    );

    final id = await _db.insertTicket(ticket);
    final saved = TicketModel(
      id: id,
      eventId: ticket.eventId,
      userId: ticket.userId,
      eventTitle: ticket.eventTitle,
      eventDate: ticket.eventDate,
      eventVenue: ticket.eventVenue,
      ticketType: ticket.ticketType,
      quantity: ticket.quantity,
      unitPrice: ticket.unitPrice,
      serviceFee: ticket.serviceFee,
      tax: ticket.tax,
      totalPrice: ticket.totalPrice,
      orderCode: ticket.orderCode,
    );

    lastPurchased = saved;
    _myTickets.insert(0, saved);
    notifyListeners();
    return saved;
  }

  List<TicketModel> get upcomingTickets =>
      _myTickets.where((t) => t.status == 'valid').toList();

  List<TicketModel> get usedTickets =>
      _myTickets.where((t) => t.status == 'used').toList();
}