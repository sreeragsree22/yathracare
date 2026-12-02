class FaqItem {
  final String question;
  final String answer;
  final String? category;

  const FaqItem({
    required this.question,
    required this.answer,
    this.category,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      question: json['question']?.toString() ?? json['title']?.toString() ?? '',
      answer: json['answer']?.toString() ?? json['content']?.toString() ?? json['description']?.toString() ?? '',
      category: json['category']?.toString(),
    );
  }
}

class SupportInfoModel {
  final String helpline;
  final String email;
  final String whatsapp;
  final List<FaqItem> faqs;

  const SupportInfoModel({
    this.helpline = '+91 1800 200 4567',
    this.email = 'support@yatracare.com',
    this.whatsapp = '+91 9876543210',
    this.faqs = const [],
  });

  factory SupportInfoModel.fromJson(Map<String, dynamic> json) {
    List<FaqItem> parsedFaqs = [];
    if (json['faqs'] is List) {
      parsedFaqs = (json['faqs'] as List)
          .whereType<Map<String, dynamic>>()
          .map((f) => FaqItem.fromJson(f))
          .toList();
    }

    return SupportInfoModel(
      helpline: json['helpline']?.toString() ?? json['phone']?.toString() ?? json['support_phone']?.toString() ?? '+91 1800 200 4567',
      email: json['email']?.toString() ?? json['support_email']?.toString() ?? 'support@yatracare.com',
      whatsapp: json['whatsapp']?.toString() ?? json['whatsapp_number']?.toString() ?? '+91 9876543210',
      faqs: parsedFaqs,
    );
  }
}
