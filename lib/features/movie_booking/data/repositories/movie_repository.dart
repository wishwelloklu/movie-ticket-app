import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/models/movie.dart';

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return MovieRepository(Dio());
});

class MovieRepository {
  final Dio _dio;
  
  MovieRepository(this._dio);

  Future<List<Movie>> getMovies() async {
    try {
      final response = await _dio.get('https://api.tvmaze.com/shows');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        // Take first 20 shows as mock movies to keep the list manageable
        return data.take(20).map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load movies');
      }
    } catch (e) {
      throw Exception('Error fetching movies: $e');
    }
  }
}
