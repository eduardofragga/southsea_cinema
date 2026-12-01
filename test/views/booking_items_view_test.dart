import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';

class TestCinemaDatabase extends CinemaDatabase {
  @override
  Future<List<Booking>> getBookings() async {
    return [
      Booking(
        bookingNumber: 1004,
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
      ),
    ];
  }
}

void main() {
  testWidgets('Past bookings display individual booking items',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(
          basketRepository: BasketRepository(),
          cinemaDatabase: TestCinemaDatabase(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Booking 1004'), findsOneWidget);
    expect(find.text('The Intern'), findsOneWidget);
    expect(find.text('Home Alone'), findsOneWidget);
    expect(find.text('2 ticket(s) × £7.50'), findsOneWidget);
    expect(find.text('1 ticket(s) × £7.50'), findsOneWidget);
    expect(find.text('£15.00'), findsOneWidget);
    expect(find.text('£7.50'), findsOneWidget);
    expect(find.text('£22.50'), findsOneWidget);
  });
}
