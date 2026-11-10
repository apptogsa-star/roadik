class FAQResponse {
  final bool status;
  final String message;
  final List<FAQModel> data;

  FAQResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory FAQResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;
    final rawFaqs = data['faqs'] ?? data['faq'] ?? data['faq_items'] ?? data['items'] ?? json['data'];

    return FAQResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: _parseFaqs(rawFaqs),
    );
  }

  static List<FAQModel> _parseFaqs(dynamic rawFaqs) {
    if (rawFaqs is List) {
      return rawFaqs
          .map((x) => FAQModel.fromJson(Map<String, dynamic>.from(x as Map)))
          .toList();
    }
    return const [];
  }
}

class FAQModel {
  final int id;
  final String question;
  final String answer;

  FAQModel({
    required this.id,
    required this.question,
    required this.answer,
  });

  factory FAQModel.fromJson(Map<String, dynamic> json) {
    return FAQModel(
      id: json['id'] ?? 0,
      question: json['question']?.toString() ?? json['title']?.toString() ?? '',
      answer: json['answer']?.toString() ?? json['description']?.toString() ?? json['content']?.toString() ?? '',
    );
  }
}
