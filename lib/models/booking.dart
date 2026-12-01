class Booking {
  final int? id;
  final int bookingNumber;
  final String summary;
  final double total;
  final DateTime date;

  const Booking({
    this.id,
    required this.bookingNumber,
    required this.summary,
    required this.total,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingNumber': bookingNumber,
      'summary': summary,
      'total': total,
      'date': date.toIso8601String(),
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'],
      bookingNumber: map['bookingNumber'],
      summary: map['summary'],
      total: (map['total'] as num).toDouble(),
      date: DateTime.parse(map['date']),
    );
  }
}
