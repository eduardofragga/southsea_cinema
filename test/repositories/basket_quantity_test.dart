import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Adding the same movie increases its ticket quantity', () async {
    final basket = BasketRepository();
    final movie = (await MovieRepository().getMovies()).first;

    basket.addTickets(movie, 2);
    basket.addTickets(movie, 3);

    expect(basket.getTickets().length, 1);
    expect(basket.getTickets()[movie], 5);
    expect(basket.getTotal(), 37.50);
  });
}
