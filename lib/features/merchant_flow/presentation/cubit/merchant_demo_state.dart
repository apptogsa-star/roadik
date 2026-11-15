import '../../domain/entities/merchant_demo_models.dart';

class MerchantDemoState {
  const MerchantDemoState({
    this.reels = const [],
    this.leads = const [],
    this.isLoading = false,
    this.isLoaded = false,
  });

  final List<DemoReel> reels;
  final List<DemoLead> leads;
  final bool isLoading;
  final bool isLoaded;

  MerchantDemoState copyWith({
    List<DemoReel>? reels,
    List<DemoLead>? leads,
    bool? isLoading,
    bool? isLoaded,
  }) => MerchantDemoState(
    reels: reels ?? this.reels,
    leads: leads ?? this.leads,
    isLoading: isLoading ?? this.isLoading,
    isLoaded: isLoaded ?? this.isLoaded,
  );
}
