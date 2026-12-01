import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  late CinemaDatabase cinemaDatabase;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    cinemaDatabase = CinemaDatabase();
    await cinemaDatabase.openInMemory();
  });

  tearDown(() async {
    await cinemaDatabase.close();
  });

  test('Database contains two sample bookings', () async {
    final bookings = await cinemaDatabase.getBookings();

    expect(bookings.length, 2);
  });

  test('Bookings are ordered by highest booking number first', () async {
    final bookings = await cinemaDatabase.getBookings();

    expect(bookings.first.bookingNumber, 1002);
    expect(bookings.last.bookingNumber, 1001);
  });

  test('Next booking number is 1003', () async {
    final number = await cinemaDatabase.getNextBookingNumber();

    expect(number, 1003);
  });

  test('A booking can be saved and retrieved', () async {
    final date = DateTime(2026, 12, 1);

    final booking = Booking(
      bookingNumber: 1003,
      summary: '2 tickets for Avatar',
      total: 16.00,
      date: date,
    );

    await cinemaDatabase.saveBooking(booking);

    final bookings = await cinemaDatabase.getBookings();

    expect(bookings.length, 3);
    expect(bookings.first.id, isNotNull);
    expect(bookings.first.bookingNumber, 1003);
    expect(bookings.first.summary, '2 tickets for Avatar');
    expect(bookings.first.total, 16.00);
    expect(bookings.first.date, date);
  });

  test('Next booking number increases after saving', () async {
    final booking = Booking(
      bookingNumber: 1003,
      summary: '1 cinema ticket',
      total: 8.00,
      date: DateTime(2026, 12, 1),
    );

    await cinemaDatabase.saveBooking(booking);

    final number = await cinemaDatabase.getNextBookingNumber();

    expect(number, 1004);
  });

  test('Empty database starts numbering at 1001', () async {
    final db = await cinemaDatabase.database;
    await db.delete('bookings');

    final number = await cinemaDatabase.getNextBookingNumber();

    expect(number, 1001);
  });
}
