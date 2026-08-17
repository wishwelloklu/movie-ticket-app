import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/models/movie.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/repositories/movie_repository.dart';

final moviesProvider = FutureProvider<List<Movie>>((ref) async {
  final repository = ref.watch(movieRepositoryProvider);
  return await repository.getMovies();
});
