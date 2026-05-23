class TicketModel {
  final int? id;
  final int eventId;
  final int userId;
  final String eventTitle;
  final String eventDate;
  final String eventVenue;
  final String ticketType;
  final String gate;
  final int quantity;
  final double unitPrice;
  final double serviceFee;
  final double tax;
  final double totalPrice;
  final String orderCode;
  final String status; // valid / used / cancelled
  final String? purchasedAt;

  TicketModel({
    this.id,
    required this.eventId,
    required this.userId,
    required this.eventTitle,
    required this.eventDate,
    required this.eventVenue,
    required this.ticketType,
    this.gate = 'Gate A',
    required this.quantity,
    required this.unitPrice,
    this.serviceFee = 15000,
    this.tax = 0,
    required this.totalPrice,
    required this.orderCode,
    this.status = 'valid',
    this.purchasedAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'event_id': eventId,
        'user_id': userId,
        'event_title': eventTitle,
        'event_date': eventDate,
        'event_venue': eventVenue,
        'ticket_type': ticketType,
        'gate': gate,
        'quantity': quantity,
        'unit_price': unitPrice,
        'service_fee': serviceFee,
        'tax': tax,
        'total_price': totalPrice,
        'order_code': orderCode,
        'status': status,
        'purchased_at': purchasedAt ?? DateTime.now().toIso8601String(),
      };

  factory TicketModel.fromMap(Map<String, dynamic> map) => TicketModel(
        id: map['id'],
        eventId: map['event_id'],
        userId: map['user_id'],
        eventTitle: map['event_title'] ?? '',
        eventDate: map['event_date'] ?? '',
        eventVenue: map['event_venue'] ?? '',
        ticketType: map['ticket_type'] ?? '',
        gate: map['gate'] ?? 'Gate A',
        quantity: map['quantity'] ?? 1,
        unitPrice: (map['unit_price'] ?? 0).toDouble(),
        serviceFee: (map['service_fee'] ?? 15000).toDouble(),
        tax: (map['tax'] ?? 0).toDouble(),
        totalPrice: (map['total_price'] ?? 0).toDouble(),
        orderCode: map['order_code'] ?? '',
        status: map['status'] ?? 'valid',
        purchasedAt: map['purchased_at'],
      );
}

class TicketTypeModel {
  final int? id;
  final int eventId;
  final String name;
  final double price;
  final int quota;
  final int sold;
  final int minBuy;
  final int maxBuy;

  TicketTypeModel({
    this.id,
    required this.eventId,
    required this.name,
    required this.price,
    required this.quota,
    this.sold = 0,
    this.minBuy = 1,
    this.maxBuy = 5,
  });

  int get remaining => quota - sold;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'event_id': eventId,
        'name': name,
        'price': price,
        'quota': quota,
        'sold': sold,
        'min_buy': minBuy,
        'max_buy': maxBuy,
      };

  factory TicketTypeModel.fromMap(Map<String, dynamic> map) => TicketTypeModel(
        id: map['id'],
        eventId: map['event_id'],
        name: map['name'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        quota: map['quota'] ?? 0,
        sold: map['sold'] ?? 0,
        minBuy: map['min_buy'] ?? 1,
        maxBuy: map['max_buy'] ?? 5,
      );
}