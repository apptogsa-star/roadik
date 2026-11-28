import 'package:roadik/features/more/domain/entities/faq.dart';

export 'package:roadik/features/more/domain/entities/faq.dart';

class FAQResponse {
  final bool status;
  final String message;
  final List<FAQ> data;

  FAQResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory FAQResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final rawFaqs =
        data['faqs'] ??
        data['faq'] ??
        data['faq_items'] ??
        data['items'] ??
        json['data'];

    return FAQResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: _parseFaqs(rawFaqs),
    );
  }

  static List<FAQ> _parseFaqs(dynamic rawFaqs) {
    if (rawFaqs is List) {
      return rawFaqs
          .map((x) => FaqModel.fromJson(Map<String, dynamic>.from(x as Map)))
          .toList();
    }
    return const [];
  }
}

class FaqModel {
  static FAQ fromJson(Map<String, dynamic> json) {
    return FAQ(
      id: json['id'] ?? 0,
      question: json['question']?.toString() ?? json['title']?.toString() ?? '',
      answer:
          json['answer']?.toString() ??
          json['description']?.toString() ??
          json['content']?.toString() ??
          '',
    );
  }
}
