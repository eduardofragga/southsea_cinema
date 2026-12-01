import 'package:flutter/material.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';

class BasketView extends StatefulWidget {
  final BasketRepository basketRepository;
  final CinemaDatabase cinemaDatabase;

  const BasketView({
    super.key,
    required this.basketRepository,
    required this.cinemaDatabase,
  });

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  String _checkoutMessage = '';
  List<Booking> _bookings = [];
  bool _isCheckingOut = false;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  // Load previous bookings from the database.
  Future<void> _loadBookings() async {
    final bookings = await widget.cinemaDatabase.getBookings();

    if (!mounted) return;

    setState(() {
      _bookings = bookings;
    });
  }

  // Save the current basket as a booking.
  Future<void> _checkout() async {
    if (_isCheckingOut) return;

    setState(() {
      _isCheckingOut = true;
    });

    final tickets = widget.basketRepository.getTickets();
    final List<String> items = [];
    final List<BookingItem> bookingItems = [];

    for (final entry in tickets.entries) {
      items.add('${entry.value} × ${entry.key.title}');

      bookingItems.add(
        BookingItem(
          title: entry.key.title,
          quantity: entry.value,
          price: entry.key.ticketPrice,
        ),
      );
    }

    try {
      final bookingNumber = await widget.cinemaDatabase.getNextBookingNumber();

      final booking = Booking(
        bookingNumber: bookingNumber,
        summary: items.join(', '),
        total: widget.basketRepository.getTotal(),
        date: DateTime.now(),
        items: bookingItems,
      );

      await widget.cinemaDatabase.saveBooking(booking);

      widget.basketRepository.clearBasket();

      if (!mounted) return;

      setState(() {
        _checkoutMessage = 'Checkout complete! Booking $bookingNumber';
      });

      await _loadBookings();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to complete checkout')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tickets = widget.basketRepository.getTickets();

    String message;

    if (_checkoutMessage.isEmpty) {
      message = 'Your basket is empty';
    } else {
      message = _checkoutMessage;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Basket'),
      ),
      body: ListView(
        children: [
          if (tickets.isEmpty)
            Center(
              child: Text(message),
            )
          else ...[
            // Display each movie and its ticket quantity.
            for (final entry in tickets.entries)
              ListTile(
                title: Text(entry.key.title),
                subtitle: Text(
                  '${entry.value} ticket(s) × ${entry.key.formattedPrice}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '£${(entry.key.ticketPrice * entry.value).toStringAsFixed(2)}',
                    ),
                    IconButton(
                      key: Key('delete-${entry.key.id}'),
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        if (!_isCheckingOut) {
                          setState(() {
                            widget.basketRepository.removeTickets(entry.key);
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),

            // Display the total price.
            ListTile(
              title: const Text('Total'),
              trailing: Text(
                '£${widget.basketRepository.getTotal().toStringAsFixed(2)}',
              ),
            ),

            // Checkout button.
            PrimaryButton(
              label: 'Checkout',
              onPressed: _checkout,
            ),
          ],

          // Display past bookings.
          const Divider(),

          const ListTile(
            title: Text('Past Bookings'),
          ),

          if (_bookings.isEmpty)
            const Center(
              child: Text('No past bookings'),
            )
          else
            for (final booking in _bookings)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    title: Text('Booking ${booking.bookingNumber}'),
                    subtitle:
                        booking.items.isEmpty ? Text(booking.summary) : null,
                    trailing: Text(
                      '£${booking.total.toStringAsFixed(2)}',
                    ),
                  ),
                  for (final item in booking.items)
                    ListTile(
                      title: Text(item.title),
                      subtitle: Text(
                        '${item.quantity} ticket(s) × £${item.price.toStringAsFixed(2)}',
                      ),
                      trailing: Text(
                        '£${item.lineTotal.toStringAsFixed(2)}',
                      ),
                    ),
                  const Divider(),
                ],
              ),
        ],
      ),
    );
  }
}
