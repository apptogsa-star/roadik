import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'core/network/api_client.dart';
import 'core/network/fcm_service.dart';
import 'core/theme/theme_cubit.dart';
import 'core/localization/localization_cubit.dart';
import 'core/services/payment_service.dart';

// Auth
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/domin/repositories/auth_repository.dart';
import 'features/auth/domin/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

// Home
import 'features/home/data/datasources/home_remote_data_source.dart';
import 'features/home/data/repositories/home_repository.dart';
import 'features/home/presentation/cubit/home_cubit.dart';

// Products
import 'features/products/data/datasources/product_remote_data_source.dart';
import 'features/products/domain/repositories/product_repository.dart';
import 'features/products/data/repositories/product_repository_impl.dart';
import 'features/products/presentation/cubit/product_details_cubit.dart';

// Categories
import 'features/categories/data/datasources/category_remote_data_source.dart';
import 'features/categories/domain/repositories/category_repository.dart';
import 'features/categories/data/repositories/category_repository_impl.dart';

// Favorites
import 'features/favorites/data/datasources/favorites_remote_data_source.dart';
import 'features/favorites/data/repositories/favorites_repository_impl.dart';
import 'features/favorites/presentation/cubit/favorites_cubit.dart';
import 'core/constants/app_features.dart';

// My Orders
import 'features/my_orders/data/datasources/my_orders_remote_data_source.dart';
import 'features/my_orders/domin/repositories/my_orders_repository.dart';
import 'features/my_orders/presentation/cubit/my_orders_cubit.dart';

// Profile
import 'features/profile/data/datasources/profile_remote_data_source.dart';
import 'features/profile/data/repositories/profile_repository.dart';
import 'features/profile/presentation/cubit/profile_cubit.dart';

// More
import 'features/more/data/datasources/more_remote_data_source.dart';
import 'features/more/domain/repositories/more_repository.dart';
import 'features/more/data/repositories/more_repository_impl.dart';
import 'features/more/presentation/cubit/faq_cubit.dart';

// Cart
import 'features/cart/data/datasources/cart_remote_data_source.dart';
import 'features/cart/domain/repositories/cart_repository.dart';
import 'features/cart/data/repositories/cart_repository_impl.dart';
import 'features/cart/presentation/cubit/cart_cubit.dart';

// Stores
import 'features/stores/data/datasources/stores_remote_data_source.dart';
import 'features/stores/domain/repositories/stores_repository.dart';
import 'features/stores/data/repositories/stores_repository_impl.dart';
import 'features/stores/presentation/cubit/store_details_cubit.dart';

// Checkout
import 'features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'features/checkout/domain/repositories/checkout_repository.dart';
import 'features/checkout/data/repositories/checkout_repository_impl.dart';
import 'features/checkout/domain/usecases/get_checkout_context_usecase.dart';
import 'features/checkout/domain/usecases/get_areas_by_city_usecase.dart';
import 'features/checkout/domain/usecases/get_shipping_quote_usecase.dart';
import 'features/checkout/domain/usecases/place_order_usecase.dart';
import 'features/checkout/domain/usecases/confirm_payment_usecase.dart';
import 'features/checkout/presentation/cubit/checkout_cubit.dart';
import 'features/chat/data/lead_chat_api.dart';
import 'features/merchant_flow/data/repositories/mock_merchant_demo_repository.dart';
import 'features/merchant_flow/domain/repositories/merchant_demo_repository.dart';
import 'features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => ApiClient(dio: sl()));
  sl.registerLazySingleton(() => FcmService(apiClient: sl()));
  sl.registerLazySingleton(() => LeadChatApi(apiClient: sl()));
  sl.registerLazySingleton<MerchantDemoRepository>(
    () => MockMerchantDemoRepository(),
  );
  sl.registerFactory(() => MerchantDemoCubit(repository: sl()));

  // Core
  sl.registerFactory(() => ThemeCubit());
  sl.registerFactory(() => LocalizationCubit());
  sl.registerLazySingleton(() => PaymentService(sl()));

  // Auth
  sl.registerFactory(() => AuthCubit(authRepository: sl(), fcmService: sl()));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl()),
  );

  // Home
  sl.registerFactory(
    () => HomeCubit(
      repository: sl(),
      productRepository: sl(),
      categoryRepository: sl(),
    ),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(apiClient: sl()),
  );

  // Products
  sl.registerFactory(() => ProductDetailsCubit(repository: sl()));
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(apiClient: sl()),
  );

  // Categories
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSourceImpl(apiClient: sl()),
  );

  // My Orders
  sl.registerFactory(
    () => MyOrdersCubit(repository: sl(), paymentService: sl()),
  );
  sl.registerLazySingleton<MyOrderRepository>(
    () => MyOrderRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MyOrdersRemoteDataSource>(
    () => MyOrdersRemoteDataSourceImpl(apiClient: sl()),
  );

  // Favorites
  if (AppFeatures.favorites) {
    sl.registerFactory(() => FavoritesCubit(repository: sl()));
    sl.registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(remoteDataSource: sl()),
    );
    sl.registerLazySingleton<FavoritesRemoteDataSource>(
      () => FavoritesRemoteDataSourceImpl(apiClient: sl()),
    );
  }

  // Profile
  sl.registerFactory(() => ProfileCubit(repository: sl()));
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(apiClient: sl()),
  );

  // More
  sl.registerFactory(() => FAQCubit(repository: sl()));
  sl.registerLazySingleton<MoreRepository>(
    () => MoreRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MoreRemoteDataSource>(
    () => MoreRemoteDataSourceImpl(apiClient: sl()),
  );

  // Cart
  sl.registerFactory(() => CartCubit(repository: sl()));
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(client: sl()),
  );

  // Stores
  sl.registerFactory(() => StoreDetailsCubit(repository: sl()));
  sl.registerLazySingleton<StoresRepository>(
    () => StoresRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<StoresRemoteDataSource>(
    () => StoresRemoteDataSourceImpl(apiClient: sl()),
  );

  // Checkout
  sl.registerFactory(
    () => CheckoutCubit(
      getCheckoutContextUseCase: sl(),
      getAreasByCityUseCase: sl(),
      getShippingQuoteUseCase: sl(),
      placeOrderUseCase: sl(),
      paymentService: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetCheckoutContextUseCase(sl()));
  sl.registerLazySingleton(() => GetAreasByCityUseCase(sl()));
  sl.registerLazySingleton(() => GetShippingQuoteUseCase(sl()));
  sl.registerLazySingleton(() => PlaceOrderUseCase(sl()));
  sl.registerLazySingleton(() => ConfirmPaymentUseCase(sl()));
  sl.registerLazySingleton<CheckoutRepository>(
    () => CheckoutRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<CheckoutRemoteDataSource>(
    () => CheckoutRemoteDataSourceImpl(apiClient: sl()),
  );
}
