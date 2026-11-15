enum DemoReelStatus { published, draft, sold, hidden }

enum DemoLeadStatus { waiting, replied, negotiating, done }

enum DemoLeadSource { profile, reel }

enum DemoContactChannel { chat, whatsapp, phone }

class DemoReel {
  const DemoReel({
    required this.id,
    required this.title,
    required this.caption,
    required this.topic,
    required this.status,
    required this.views,
    required this.likes,
    required this.saves,
    required this.messages,
    this.vehicleBrand = '',
    this.vehicleModel = '',
    this.vehicleYear = '',
    this.mileage = '',
    this.generation = '',
    this.price = '',
  });

  final String id;
  final String title;
  final String caption;
  final String topic;
  final DemoReelStatus status;
  final int views;
  final int likes;
  final int saves;
  final int messages;
  final String vehicleBrand;
  final String vehicleModel;
  final String vehicleYear;
  final String mileage;
  final String generation;
  final String price;

  DemoReel copyWith({
    String? title,
    String? caption,
    String? topic,
    DemoReelStatus? status,
    int? views,
    int? likes,
    int? saves,
    int? messages,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehicleYear,
    String? mileage,
    String? generation,
    String? price,
  }) => DemoReel(
    id: id,
    title: title ?? this.title,
    caption: caption ?? this.caption,
    topic: topic ?? this.topic,
    status: status ?? this.status,
    views: views ?? this.views,
    likes: likes ?? this.likes,
    saves: saves ?? this.saves,
    messages: messages ?? this.messages,
    vehicleBrand: vehicleBrand ?? this.vehicleBrand,
    vehicleModel: vehicleModel ?? this.vehicleModel,
    vehicleYear: vehicleYear ?? this.vehicleYear,
    mileage: mileage ?? this.mileage,
    generation: generation ?? this.generation,
    price: price ?? this.price,
  );
}

class DemoLead {
  const DemoLead({
    required this.id,
    required this.customerName,
    required this.contextLabel,
    required this.message,
    required this.source,
    required this.channel,
    required this.status,
    required this.updatedAt,
    this.sellerReply = '',
    this.rating,
    this.review = '',
    this.isCustomerRequest = false,
  });

  final String id;
  final String customerName;
  final String contextLabel;
  final String message;
  final DemoLeadSource source;
  final DemoContactChannel channel;
  final DemoLeadStatus status;
  final DateTime updatedAt;
  final String sellerReply;
  final int? rating;
  final String review;
  final bool isCustomerRequest;

  DemoLead copyWith({
    DemoLeadStatus? status,
    DateTime? updatedAt,
    String? sellerReply,
    int? rating,
    String? review,
    bool? isCustomerRequest,
  }) => DemoLead(
    id: id,
    customerName: customerName,
    contextLabel: contextLabel,
    message: message,
    source: source,
    channel: channel,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
    sellerReply: sellerReply ?? this.sellerReply,
    rating: rating ?? this.rating,
    review: review ?? this.review,
    isCustomerRequest: isCustomerRequest ?? this.isCustomerRequest,
  );
}
