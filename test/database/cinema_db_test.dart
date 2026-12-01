import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';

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

  // Worksheet 8: booking items.

  test('Booking items can be saved and retrieved', () async {
    final booking = Booking(
      bookingNumber: 1003,
      summary: '2 × The Intern, 1 × Home Alone',
      total: 22.50,
      date: DateTime(2026, 12, 1),
      items: const [
        BookingItem(
          title: 'The Intern',
          quantity: 2,
          price: 7.50,
        ),
        BookingItem(
          title: 'Home Alone',
          quantity: 1,
          price: 7.50,
        ),
      ],
    );

    await cinemaDatabase.saveBooking(booking);

    final bookings = await cinemaDatabase.getBookings();
    final items = bookings.first.items;

    expect(items.length, 2);

    expect(items[0].title, 'The Intern');
    expect(items[0].quantity, 2);
    expect(items[0].price, 7.50);
    expect(items[0].lineTotal, 15.00);

    expect(items[1].title, 'Home Alone');
    expect(items[1].quantity, 1);
    expect(items[1].lineTotal, 7.50);

    expect(bookings.first.total, 22.50);
  });

  test('Older bookings have no booking items', () async {
    final bookings = await cinemaDatabase.getBookings();

    expect(bookings.first.items.isEmpty, true);
    expect(bookings.first.summary, '3 cinema tickets');

    expect(bookings.last.items.isEmpty, true);
    expect(bookings.last.summary, '2 cinema tickets');
  });

  test('Failed item insertion rolls back the entire booking', () async {
    final booking = Booking(
      bookingNumber: 1003,
      summary: 'Invalid booking',
      total: 15.00,
      date: DateTime(2026, 12, 1),
      items: const [
        BookingItem(
          title: 'The Intern',
          quantity: 2,
          price: 7.50,
        ),
        BookingItem(
          title: 'Home Alone',
          quantity: 0,
          price: 7.50,
        ),
      ],
    );

    await expectLater(
      cinemaDatabase.saveBooking(booking),
      throwsA(isA<DatabaseException>()),
    );

    final bookings = await cinemaDatabase.getBookings();
    final db = await cinemaDatabase.database;
    final items = await db.query('booking_items');

    expect(bookings.length, 2);
    expect(items.isEmpty, true);
    expect(await cinemaDatabase.getNextBookingNumber(), 1003);
  });

  test('Deleting a booking also deletes its items', () async {
    final booking = Booking(
      bookingNumber: 1003,
      summary: '2 × Home Alone',
      total: 15.00,
      date: DateTime(2026, 12, 1),
      items: const [
        BookingItem(
          title: 'Home Alone',
          quantity: 2,
          price: 7.50,
        ),
      ],
    );

    final bookingId = await cinemaDatabase.saveBooking(booking);

    final db = await cinemaDatabase.database;

    await db.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [bookingId],
    );

    final items = await db.query('booking_items');

    expect(items.isEmpty, true);
  });
}
