import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:southsea_cinema/database/cinema_db.dart';

void main() {
  test('Database upgrade preserves existing bookings', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final originalPath = await getDatabasesPath();
    final directory = await Directory.systemTemp.createTemp('cinema_test');
    await databaseFactory.setDatabasesPath(directory.path);

    final cinemaDatabase = CinemaDatabase();

    try {
      final path = join(directory.path, 'cinema.db');

      final oldDatabase = await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE bookings (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              bookingNumber INTEGER NOT NULL UNIQUE,
              summary TEXT NOT NULL,
              total REAL NOT NULL,
              date TEXT NOT NULL
            )
          ''');
        },
      );

      await oldDatabase.insert('bookings', {
        'bookingNumber': 1003,
        'summary': '2 × Home Alone',
        'total': 15.00,
        'date': '2026-12-01',
      });

      await oldDatabase.close();

      final bookings = await cinemaDatabase.getBookings();
      final db = await cinemaDatabase.database;

      expect(await db.getVersion(), 2);
      expect(bookings.length, 1);
      expect(bookings.first.bookingNumber, 1003);
      expect(bookings.first.summary, '2 × Home Alone');
      expect(bookings.first.total, 15.00);
      expect(bookings.first.items.isEmpty, true);

      final items = await db.query('booking_items');

      expect(items.isEmpty, true);
    } finally {
      await cinemaDatabase.close();
      await databaseFactory.setDatabasesPath(originalPath);
      await directory.delete(recursive: true);
    }
  });
}
