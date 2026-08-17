import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_ticket_booking/core/theme/app_colors.dart';
import 'package:movie_ticket_booking/features/movie_booking/presentation/controllers/movies_controller.dart';
import 'package:movie_ticket_booking/features/movie_booking/presentation/pages/movie_details_page.dart';
import 'package:movie_ticket_booking/features/movie_booking/presentation/widgets/movie_card.dart';
import 'package:movie_ticket_booking/features/auth/presentation/pages/profile_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moviesAsync = ref.watch(moviesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Now Showing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: AppColors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
          ),
        ],
      ),
      body: moviesAsync.when(
        data: (movies) {
          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MovieCard(
                movie: movie,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MovieDetailsPage(movie: movie),
                    ),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.lightAsh),
        ),
        error: (error, stack) => Center(
          child: Text(
            'Error loading movies: $error',
            style: const TextStyle(color: AppColors.red),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
