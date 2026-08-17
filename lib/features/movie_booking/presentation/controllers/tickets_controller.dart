import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/models/ticket.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/repositories/ticket_repository.dart';
import 'package:movie_ticket_booking/features/auth/presentation/controllers/auth_controller.dart';

final ticketsProvider = StateNotifierProvider<TicketsNotifier, List<Ticket>>((ref) {
  final repository = ref.watch(ticketRepositoryProvider);
  final user = ref.watch(authControllerProvider);
  return TicketsNotifier(repository, user?.id);
});

class TicketsNotifier extends StateNotifier<List<Ticket>> {
  final TicketRepository _repository;
  final String? _userId;

  TicketsNotifier(this._repository, this._userId) : super([]) {
    _loadTickets();
  }

  void _loadTickets() {
    if (_userId == null) {
      state = [];
      return;
    }
    
    final allTickets = _repository.getTickets();
    state = allTickets.where((t) => t.userId == _userId).toList();
  }

  Future<void> bookTicket(Ticket ticket) async {
    await _repository.saveTicket(ticket);
    _loadTickets();
  }
}
