import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_ticket_booking/core/services/storage_service.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/models/ticket.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return TicketRepository(storageService);
});

class TicketRepository {
  final StorageService _storageService;
  static const String _ticketsKey = 'booked_tickets';

  TicketRepository(this._storageService);

  List<Ticket> getTickets() {
    return _storageService.getList<Ticket>(
      _ticketsKey,
      (json) => Ticket.fromJson(json),
    );
  }

  Future<void> saveTicket(Ticket ticket) async {
    final tickets = getTickets();
    tickets.add(ticket);
    await _storageService.setList<Ticket>(
      _ticketsKey,
      tickets,
      (t) => t.toJson(),
    );
  }
}
