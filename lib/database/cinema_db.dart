import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';

class CinemaDatabase {
  Database? _database;

  Future<Database> get database async {
    if (_database == null) {
      final path = join(
        await getDatabasesPath(),
        'cinema.db',
      );

      _database = await openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
      );
    }

    return _database!;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookingNumber INTEGER NOT NULL UNIQUE,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.insert(
      'bookings',
      Booking(
        bookingNumber: 1001,
        summary: '2 cinema tickets',
        total: 16.00,
        date: DateTime(2026, 11, 20),
      ).toMap(),
    );

    await db.insert(
      'bookings',
      Booking(
        bookingNumber: 1002,
        summary: '3 cinema tickets',
        total: 24.00,
        date: DateTime(2026, 11, 21),
      ).toMap(),
    );
  }

  Future<int> saveBooking(Booking booking) async {
    final db = await database;
    return await db.insert('bookings', booking.toMap());
  }

  Future<List<Booking>> getBookings() async {
    final db = await database;

    final maps = await db.query(
      'bookings',
      orderBy: 'bookingNumber DESC',
    );

    final List<Booking> bookings = [];

    for (final map in maps) {
      bookings.add(Booking.fromMap(map));
    }

    return bookings;
  }

  Future<int> getNextBookingNumber() async {
    final bookings = await getBookings();

    if (bookings.isEmpty) {
      return 1001;
    } else {
      return bookings.first.bookingNumber + 1;
    }
  }

  Future<void> openInMemory() async {
    await close();

    _database = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
