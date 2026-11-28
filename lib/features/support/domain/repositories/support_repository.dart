import '../entities/support_ticket.dart';

abstract class SupportRepository {
  Future<List<String>> getCategories();

  Future<SupportTicketList> getTickets({
    String? status,
    String? category,
    int perPage = 20,
  });

  Future<SupportTicket> getTicket(String reference);

  Future<SupportTicket> createTicket({
    required String category,
    required String subject,
    required String body,
  });

  Future<SupportTicket> replyToTicket({
    required String reference,
    required String body,
  });
}
