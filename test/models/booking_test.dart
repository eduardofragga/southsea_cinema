import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  final date = DateTime(2026, 12, 1);

  final booking = Booking(
    id: 1,
    bookingNumber: 1001,
    summary: '2 tickets for Avatar',
    total: 16.00,
    date: date,
  );

  test('Booking stores its values correctly', () {
    expect(booking.id, 1);
    expect(booking.bookingNumber, 1001);
    expect(booking.summary, '2 tickets for Avatar');
    expect(booking.total, 16.00);
    expect(booking.date, date);
  });

  test('Booking can be created without an id', () {
    final newBooking = Booking(
      bookingNumber: 1002,
      summary: '1 ticket for Avatar',
      total: 8.00,
      date: date,
    );

    expect(newBooking.id, isNull);
  });

  test('Booking converts to a map', () {
    final map = booking.toMap();

    expect(map['id'], 1);
    expect(map['bookingNumber'], 1001);
    expect(map['summary'], '2 tickets for Avatar');
    expect(map['total'], 16.00);
    expect(map['date'], date.toIso8601String());
  });

  test('Booking can be created from a map', () {
    final result = Booking.fromMap({
      'id': 1,
      'bookingNumber': 1001,
      'summary': '2 tickets for Avatar',
      'total': 16.00,
      'date': date.toIso8601String(),
    });

    expect(result.id, 1);
    expect(result.bookingNumber, 1001);
    expect(result.summary, '2 tickets for Avatar');
    expect(result.total, 16.00);
    expect(result.date, date);
  });

  test('Booking can be converted to a map and back', () {
    final result = Booking.fromMap(booking.toMap());

    expect(result.id, booking.id);
    expect(result.bookingNumber, booking.bookingNumber);
    expect(result.summary, booking.summary);
    expect(result.total, booking.total);
    expect(result.date, booking.date);
  });
}
