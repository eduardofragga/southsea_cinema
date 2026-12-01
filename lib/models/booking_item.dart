class BookingItem {
  final String title;
  final int quantity;
  final double price;

  const BookingItem({
    required this.title,
    required this.quantity,
    required this.price,
  });

  double get lineTotal {
    return price * quantity;
  }

  Map<String, dynamic> toMap(int bookingId) {
    return {
      'bookingId': bookingId,
      'title': title,
      'quantity': quantity,
      'price': price,
    };
  }

  factory BookingItem.fromMap(Map<String, dynamic> map) {
    return BookingItem(
      title: map['title'],
      quantity: map['quantity'],
      price: (map['price'] as num).toDouble(),
    );
  }
}
