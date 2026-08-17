class Movie {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String genre;
  final String duration;
  final double rating;

  const Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.genre,
    required this.duration,
    required this.rating,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    // TVMaze specific parsing
    final show = json; 
    
    // Fallback logic for missing fields
    final id = show['id']?.toString() ?? '';
    final title = show['name'] ?? 'Unknown';
    
    // Strip HTML from summary
    String rawSummary = show['summary'] ?? 'No description available.';
    final RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
    final description = rawSummary.replaceAll(exp, '').trim();
    
    final imageMap = show['image'] as Map<String, dynamic>?;
    final imageUrl = imageMap?['original'] ?? imageMap?['medium'] ?? '';
    
    final genres = (show['genres'] as List<dynamic>?)?.join(', ') ?? '';
    
    final runtime = show['runtime'] as int? ?? 0;
    final duration = '${runtime}m';
    
    final ratingMap = show['rating'] as Map<String, dynamic>?;
    final rating = (ratingMap?['average'] as num?)?.toDouble() ?? 0.0;

    return Movie(
      id: id,
      title: title,
      description: description,
      imageUrl: imageUrl,
      genre: genres,
      duration: duration,
      rating: rating,
    );
  }
}
