import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';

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
        version: 2,
        onConfigure: _configureDatabase,
        onCreate: _createDatabase,
        onUpgrade: _upgradeDatabase,
      );
    }

    return _database!;
  }

  Future<void> _configureDatabase(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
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

    await _createBookingItemsTable(db);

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

  Future<void> _createBookingItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE booking_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookingId INTEGER NOT NULL,
        title TEXT NOT NULL,
        quantity INTEGER NOT NULL CHECK (quantity > 0),
        price REAL NOT NULL CHECK (price >= 0),
        FOREIGN KEY (bookingId) REFERENCES bookings(id)
          ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createBookingItemsTable(db);
    }
  }

  Future<int> saveBooking(Booking booking) async {
    final db = await database;

    return await db.transaction((txn) async {
      final bookingId = await txn.insert(
        'bookings',
        booking.toMap(),
      );

      for (final item in booking.items) {
        await txn.insert(
          'booking_items',
          item.toMap(bookingId),
        );
      }

      return bookingId;
    });
  }

  Future<List<Booking>> getBookings() async {
    final db = await database;

    final maps = await db.query(
      'bookings',
      orderBy: 'bookingNumber DESC',
    );

    final List<Booking> bookings = [];

    for (final map in maps) {
      final itemMaps = await db.query(
        'booking_items',
        where: 'bookingId = ?',
        whereArgs: [map['id']],
        orderBy: 'id ASC',
      );

      final List<BookingItem> items = [];

      for (final itemMap in itemMaps) {
        items.add(BookingItem.fromMap(itemMap));
      }

      bookings.add(
        Booking.fromMap(map, items: items),
      );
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
      version: 2,
      onConfigure: _configureDatabase,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
