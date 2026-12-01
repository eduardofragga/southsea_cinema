import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking_item.dart';

void main() {
  test('Booking item calculates the correct line total', () {
    const item = BookingItem(
      title: 'Home Alone',
      quantity: 2,
      price: 7.50,
    );

    expect(item.lineTotal, 15.00);
  });

  test('Booking item converts to a map', () {
    const item = BookingItem(
      title: 'Home Alone',
      quantity: 2,
      price: 7.50,
    );

    final map = item.toMap(1);

    expect(map['bookingId'], 1);
    expect(map['title'], 'Home Alone');
    expect(map['quantity'], 2);
    expect(map['price'], 7.50);
  });

  test('Booking item can be created from a map', () {
    final item = BookingItem.fromMap({
      'title': 'Home Alone',
      'quantity': 2,
      'price': 7.50,
    });

    expect(item.title, 'Home Alone');
    expect(item.quantity, 2);
    expect(item.price, 7.50);
    expect(item.lineTotal, 15.00);
  });
}
