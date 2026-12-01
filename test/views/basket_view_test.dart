import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';

class TestCinemaDatabase extends CinemaDatabase {
  final List<Booking> bookings = [];

  @override
  Future<List<Booking>> getBookings() async {
    return List.of(bookings);
  }

  @override
  Future<int> getNextBookingNumber() async {
    if (bookings.isEmpty) {
      return 1001;
    } else {
      return bookings.first.bookingNumber + 1;
    }
  }

  @override
  Future<int> saveBooking(Booking booking) async {
    bookings.insert(0, booking);
    return bookings.length;
  }
}

void main() {
  testWidgets('Basket displays tickets and total', (WidgetTester tester) async {
    final basket = BasketRepository();
    final database = TestCinemaDatabase();

    final movie = await tester.runAsync(() async {
      return (await MovieRepository().getMovies()).first;
    });

    basket.addTickets(movie!, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          basketRepository: basket,
          cinemaDatabase: database,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('The Intern'), findsOneWidget);
    expect(find.text('2 ticket(s) × £7.50'), findsOneWidget);
    expect(find.text('£15.00'), findsNWidgets(2));
  });

  testWidgets('Removing tickets updates the basket',
      (WidgetTester tester) async {
    final basket = BasketRepository();
    final database = TestCinemaDatabase();

    final movie = await tester.runAsync(() async {
      return (await MovieRepository().getMovies()).first;
    });

    basket.addTickets(movie!, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          basketRepository: basket,
          cinemaDatabase: database,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(basket.getTickets().isEmpty, true);
  });

  testWidgets('Checkout saves booking and clears the basket',
      (WidgetTester tester) async {
    final basket = BasketRepository();
    final database = TestCinemaDatabase();

    final movie = await tester.runAsync(() async {
      return (await MovieRepository().getMovies()).first;
    });

    basket.addTickets(movie!, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          basketRepository: basket,
          cinemaDatabase: database,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    expect(
      find.text('Checkout complete! Booking 1001'),
      findsOneWidget,
    );

    expect(basket.getTickets().isEmpty, true);
    expect(basket.getTotal(), 0.0);

    final bookings = await database.getBookings();

    expect(bookings.length, 1);
    expect(bookings.first.bookingNumber, 1001);
    expect(bookings.first.summary, '2 × The Intern');
    expect(bookings.first.total, 15.00);

    expect(find.text('Booking 1001'), findsOneWidget);
  });

  testWidgets('Basket displays past bookings', (WidgetTester tester) async {
    final basket = BasketRepository();
    final database = TestCinemaDatabase();

    await database.saveBooking(
      Booking(
        bookingNumber: 1001,
        summary: '2 × The Intern',
        total: 15.00,
        date: DateTime(2026, 12, 1),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          basketRepository: basket,
          cinemaDatabase: database,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Past Bookings'), findsOneWidget);
    expect(find.text('Booking 1001'), findsOneWidget);
    expect(find.text('2 × The Intern'), findsOneWidget);
    expect(find.text('£15.00'), findsOneWidget);
  });

  testWidgets('Basket displays message when no past bookings exist',
      (WidgetTester tester) async {
    final basket = BasketRepository();
    final database = TestCinemaDatabase();

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          basketRepository: basket,
          cinemaDatabase: database,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Past Bookings'), findsOneWidget);
    expect(find.text('No past bookings'), findsOneWidget);
  });

  // Advanced exercise: remove the middle film.
  testWidgets('Removing the middle film keeps the other two',
      (WidgetTester tester) async {
    final basket = BasketRepository();
    final database = TestCinemaDatabase();

    final movies = await tester.runAsync(() async {
      return await MovieRepository().getMovies();
    });

    final firstMovie = movies![0];
    final middleMovie = movies[1];
    final lastMovie = movies[2];

    basket.addTickets(firstMovie, 1);
    basket.addTickets(middleMovie, 1);
    basket.addTickets(lastMovie, 1);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          basketRepository: basket,
          cinemaDatabase: database,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(firstMovie.title), findsOneWidget);
    expect(find.text(middleMovie.title), findsOneWidget);
    expect(find.text(lastMovie.title), findsOneWidget);

    await tester.tap(
      find.byKey(Key('delete-${middleMovie.id}')),
    );

    await tester.pumpAndSettle();

    expect(find.text(firstMovie.title), findsOneWidget);
    expect(find.text(middleMovie.title), findsNothing);
    expect(find.text(lastMovie.title), findsOneWidget);
    expect(basket.getTickets().length, 2);
  });
}
