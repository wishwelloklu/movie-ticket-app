class Ticket {
  final String id;
  final String userId; // Added userId
  final String movieId;
  final String movieTitle;
  final String showDate;
  final String showTime;
  final int quantity;
  final List<String> seatNumbers;
  final double totalAmount;

  const Ticket({
    required this.id,
    required this.userId, // Added userId
    required this.movieId,
    required this.movieTitle,
    required this.showDate,
    required this.showTime,
    required this.quantity,
    required this.seatNumbers,
    required this.totalAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'movieId': movieId,
      'movieTitle': movieTitle,
      'showDate': showDate,
      'showTime': showTime,
      'quantity': quantity,
      'seatNumbers': seatNumbers,
      'totalAmount': totalAmount,
    };
  }

  factory Ticket.fromJson(Map<String, dynamic> map) {
    return Ticket(
      id: map['id'] as String,
      userId: map['userId'] as String? ?? '', // Fallback for old data
      movieId: map['movieId'] as String,
      movieTitle: map['movieTitle'] as String,
      showDate: map['showDate'] as String,
      showTime: map['showTime'] as String,
      quantity: map['quantity'] as int,
      seatNumbers: List<String>.from(map['seatNumbers'] ?? []),
      totalAmount: (map['totalAmount'] as num).toDouble(),
    );
  }
}
