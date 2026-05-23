class EventModel {
  final int? id;
  final String title;
  final String description;
  final String genre;
  final String venue;
  final String address;
  final String date;
  final String startTime;
  final String endTime;
  final int capacity;
  final int organizerId;
  final String organizerName;
  final String status; // pending / approved / rejected
  final String? bannerPath;
  final String? createdAt;

  EventModel({
    this.id,
    required this.title,
    required this.description,
    required this.genre,
    required this.venue,
    required this.address,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.organizerId,
    required this.organizerName,
    this.status = 'pending',
    this.bannerPath,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'description': description,
        'genre': genre,
        'venue': venue,
        'address': address,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'capacity': capacity,
        'organizer_id': organizerId,
        'organizer_name': organizerName,
        'status': status,
        'banner_path': bannerPath,
        'created_at': createdAt ?? DateTime.now().toIso8601String(),
      };

  factory EventModel.fromMap(Map<String, dynamic> map) => EventModel(
        id: map['id'],
        title: map['title'],
        description: map['description'],
        genre: map['genre'] ?? '',
        venue: map['venue'] ?? '',
        address: map['address'] ?? '',
        date: map['date'] ?? '',
        startTime: map['start_time'] ?? '',
        endTime: map['end_time'] ?? '',
        capacity: map['capacity'] ?? 0,
        organizerId: map['organizer_id'],
        organizerName: map['organizer_name'] ?? '',
        status: map['status'] ?? 'pending',
        bannerPath: map['banner_path'],
        createdAt: map['created_at'],
      );

  EventModel copyWith({
    int? id,
    String? title,
    String? description,
    String? genre,
    String? venue,
    String? address,
    String? date,
    String? startTime,
    String? endTime,
    int? capacity,
    int? organizerId,
    String? organizerName,
    String? status,
    String? bannerPath,
    String? createdAt,
  }) =>
      EventModel(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        genre: genre ?? this.genre,
        venue: venue ?? this.venue,
        address: address ?? this.address,
        date: date ?? this.date,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        capacity: capacity ?? this.capacity,
        organizerId: organizerId ?? this.organizerId,
        organizerName: organizerName ?? this.organizerName,
        status: status ?? this.status,
        bannerPath: bannerPath ?? this.bannerPath,
        createdAt: createdAt ?? this.createdAt,
      );
}