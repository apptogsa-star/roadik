class AppraiserModel {
  final int id;
  final String name;
  final String title;
  final double rating;
  final int reviewCount;
  final String location;
  final int completedCount;
  final String avgTime;
  final double satisfactionRate;
  final String about;
  final List<String> certifications;
  final List<ReviewModel> reviews;
  final bool isAvailableNow;
  final String profileImage;

  AppraiserModel({
    required this.id,
    required this.name,
    required this.title,
    required this.rating,
    required this.reviewCount,
    required this.location,
    required this.completedCount,
    required this.avgTime,
    required this.satisfactionRate,
    required this.about,
    required this.certifications,
    required this.reviews,
    required this.isAvailableNow,
    required this.profileImage,
  });

  // Mock Data
  static List<AppraiserModel> get mockData => [
        AppraiserModel(
          id: 1,
          name: 'محمد عبد الله',
          title: 'مثمن عقاري معتمد',
          rating: 4.8,
          reviewCount: 124,
          location: 'الرياض، حي العليا',
          completedCount: 350,
          avgTime: '24 ساعة',
          satisfactionRate: 98.5,
          about: 'مثمن عقاري ذو خبرة تزيد عن 10 سنوات في السوق السعودي، متخصص في تقييم العقارات التجارية والسكنية بدقة عالية.',
          certifications: [
            'رخصة التقييم العقاري (الهيئة السعودية للمقيمين المعتمدين)',
            'شهادة متقدمة في التحليل المالي للعقارات'
          ],
          reviews: [
            ReviewModel(reviewerName: 'أحمد سعيد', date: '10/05/2026', comment: 'تقييم دقيق واحترافي في التعامل', rating: 5),
            ReviewModel(reviewerName: 'شركة الأفق', date: '01/05/2026', comment: 'سرعة في الإنجاز', rating: 4),
          ],
          isAvailableNow: true,
          profileImage: 'https://i.pravatar.cc/150?img=11',
        ),
        AppraiserModel(
          id: 2,
          name: 'خالد الفهد',
          title: 'مثمن مباني معتمد',
          rating: 4.5,
          reviewCount: 89,
          location: 'جدة، حي الشاطئ',
          completedCount: 210,
          avgTime: '48 ساعة',
          satisfactionRate: 95.0,
          about: 'خبرة في التقييم الصناعي والسكني، وتقييم الأراضي البيضاء.',
          certifications: [
            'رخصة الهيئة السعودية للمقيمين المعتمدين (تقييم)'
          ],
          reviews: [
            ReviewModel(reviewerName: 'مؤسسة البناء', date: '15/04/2026', comment: 'تقرير مفصل وممتاز', rating: 5),
          ],
          isAvailableNow: false,
          profileImage: 'https://i.pravatar.cc/150?img=12',
        ),
        AppraiserModel(
          id: 3,
          name: 'سالم الشمري',
          title: 'خبير تقييم أراضي',
          rating: 4.9,
          reviewCount: 312,
          location: 'الدمام، حي الفيصلية',
          completedCount: 800,
          avgTime: '12 ساعة',
          satisfactionRate: 99.0,
          about: 'متخصص في تقييم الأراضي البيضاء والعقارات السكنية في المنطقة الشرقية.',
          certifications: [
            'عضو الهيئة السعودية للمقيمين المعتمدين'
          ],
          reviews: [],
          isAvailableNow: true,
          profileImage: 'https://i.pravatar.cc/150?img=13',
        ),
        AppraiserModel(
          id: 4,
          name: 'ياسر القحطاني',
          title: 'مثمن تجاري',
          rating: 4.2,
          reviewCount: 45,
          location: 'الرياض، حي الملقا',
          completedCount: 120,
          avgTime: '3 أيام',
          satisfactionRate: 90.0,
          about: 'تقييم المولات والمحلات التجارية.',
          certifications: [
            'شهادة الهيئة للتقييم العقاري'
          ],
          reviews: [],
          isAvailableNow: true,
          profileImage: 'https://i.pravatar.cc/150?img=14',
        ),
      ];
}

class ReviewModel {
  final String reviewerName;
  final String date;
  final String comment;
  final double rating;

  ReviewModel({
    required this.reviewerName,
    required this.date,
    required this.comment,
    required this.rating,
  });
}
