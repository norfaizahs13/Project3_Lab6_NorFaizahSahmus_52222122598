class Booking {
  final String id;
  final String hallId;
  final String hallName;
  final DateTime bookingDate; // Ensure name is bookingDate
  final String startTime;    // Ensure name is startTime
  final String endTime;      // Ensure name is endTime
  final double totalAmount;
  final String status;

  Booking({
    required this.id,
    required this.hallId,
    required this.hallName,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.totalAmount,
    required this.status,
  });

  // ✅ FIX: This method must have these exact named parameters
  Booking copyWith({
    String? status,
    DateTime? bookingDate, // Check case: bookingDate
    String? startTime,   // Check case: startTime
    String? endTime,     // Check case: endTime
    double? totalAmount,
    String? hallId,
  }) {
    return Booking(
      id: this.id,
      hallId: hallId ?? this.hallId,
      hallName: this.hallName,
      bookingDate: bookingDate ?? this.bookingDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
    );
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: (json['booking_id'] ?? '').toString(),
      hallId: (json['hall_id'] ?? '').toString(),
      hallName: json['hallName'] ?? 'Unknown Hall', // This comes from our SQL JOIN
      bookingDate: DateTime.parse(json['booking_date'] ?? DateTime.now().toIso8601String()),
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      totalAmount: double.tryParse(json['total_price'].toString()) ?? 0.0,
      status: json['status'] ?? 'upcoming',
    );
  }
}