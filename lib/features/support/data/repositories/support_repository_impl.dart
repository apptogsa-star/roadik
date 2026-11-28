import '../../domain/entities/support_ticket.dart';
import '../../domain/repositories/support_repository.dart';
import '../support_api.dart';

class SupportRepositoryImpl implements SupportRepository {
  const SupportRepositoryImpl({required SupportApi api}) : _api = api;

  final SupportApi _api;

  @override
  Future<List<String>> getCategories() => _api.getCategories();

  @override
  Future<SupportTicketList> getTickets({
    String? status,
    String? category,
    int perPage = 20,
  }) => _api.getTickets(status: status, category: category, perPage: perPage);

  @override
  Future<SupportTicket> getTicket(String reference) =>
      _api.getTicket(reference);

  @override
  Future<SupportTicket> createTicket({
    required String category,
    required String subject,
    required String body,
  }) => _api.createTicket(category: category, subject: subject, body: body);

  @override
  Future<SupportTicket> replyToTicket({
    required String reference,
    required String body,
  }) => _api.replyToTicket(reference: reference, body: body);
}
