import 'package:roadik/features/categories/domain/entities/category.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';

class HomeResponse {
  final HomePayload payload;
  final List<BannerModel> banners;
  final List<PromotionBannerModel> promotionBanners;
  final List<Category> categories;
  final List<Store> featuredStores;

  HomeResponse({
    required this.payload,
    required this.banners,
    required this.promotionBanners,
    required this.categories,
    required this.featuredStores,
  });

  factory HomeResponse.fromJson(Map<String, dynamic> json) {
    final payload = HomePayload.fromJson(json);

    // Extract banners and categories for backward compatibility with existing Cubit/State
    final sliders = payload.sections
        .where((s) => s.type == 'sliders' || s.type == 'slider')
        .toList();
    final bannerList = <BannerModel>[];
    for (final section in sliders) {
      bannerList.addAll(
        section.items.map(
          (item) => BannerModel(
            id: item.raw['id'] ?? 0,
            image:
                item.raw['mobile_image']?.toString() ??
                item.raw['image']?.toString() ??
                '',
            title: item.raw['title']?.toString(),
            description: item.raw['subtitle']?.toString(),
            type: 'slider',
            buttonUrl: item.raw['link'] is Map
                ? (item.raw['link'] as Map)['url']?.toString()
                : item.raw['button_url']?.toString(),
            deepLink: item.deepLink,
            link: item.link,
          ),
        ),
      );
    }

    final catSections = payload.sections
        .where((s) => s.type == 'categories' || s.type == 'category')
        .toList();
    final categoryList = <Category>[];
    for (final section in catSections) {
      categoryList.addAll(
        section.items.map(
          (item) => Category(
            id: item.raw['id'] ?? 0,
            name: item.raw['name']?.toString() ?? '',
            slug: item.raw['slug']?.toString() ?? '',
            imageUrl: item.raw['image']?.toString(),
            subCategories: const [],
          ),
        ),
      );
    }

    final storeSections = payload.sections
        .where((s) => s.type == 'brands' || s.type == 'stores')
        .toList();
    final storeList = <Store>[];
    for (final section in storeSections) {
      storeList.addAll(
        section.items.map((item) => StoreModel.fromJson(item.raw)),
      );
    }

    return HomeResponse(
      payload: payload,
      banners: bannerList,
      promotionBanners: const [],
      categories: categoryList,
      featuredStores: storeList,
    );
  }
}
