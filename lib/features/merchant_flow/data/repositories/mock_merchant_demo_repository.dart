import '../../domain/entities/merchant_demo_models.dart';
import '../../domain/repositories/merchant_demo_repository.dart';
import '../../../../core/utils/app_strings.dart';

/// In-memory data used by the merchant journey mock until the backend API is ready.
class MockMerchantDemoRepository implements MerchantDemoRepository {
  MockMerchantDemoRepository() : _reels = _seedReels(), _leads = _seedLeads();

  final List<DemoReel> _reels;
  final List<DemoLead> _leads;

  static List<DemoReel> _seedReels() => [
    const DemoReel(
      id: 'demo-reel-vehicle-01',
      title: AppStringsCatalog02.demoVehicleTitle,
      caption: AppStringsCatalog03.demoVehicleCaption,
      topic: AppStringsCatalog02.usedCars,
      status: DemoReelStatus.published,
      views: 248,
      likes: 19,
      saves: 6,
      messages: 1,
      vehicleBrand: 'Hyundai',
      vehicleModel: 'Elantra',
      vehicleYear: '2020',
      mileage: '60,000–100,000 km',
      generation: 'AD',
    ),
    const DemoReel(
      id: 'demo-reel-general-01',
      title: AppStringsCatalog02.demoGeneralTitle,
      caption: AppStringsCatalog03.demoGeneralCaption,
      topic: AppStringsCatalog02.generalReel,
      status: DemoReelStatus.published,
      views: 132,
      likes: 11,
      saves: 3,
      messages: 0,
    ),
    const DemoReel(
      id: 'demo-reel-draft-01',
      title: AppStringsCatalog02.demoGeneralTitle,
      caption: AppStringsCatalog03.demoGeneralCaption,
      topic: AppStringsCatalog02.generalReel,
      status: DemoReelStatus.draft,
      views: 0,
      likes: 0,
      saves: 0,
      messages: 0,
    ),
  ];

  static List<DemoLead> _seedLeads() => [
    DemoLead(
      id: 'DEMO-LEAD-1001',
      customerName: AppStringsCatalog02.demoCustomerOne,
      contextLabel: AppStringsCatalog02.demoVehicleTitle,
      message: AppStringsCatalog02.demoVehicleLead,
      source: DemoLeadSource.reel,
      channel: DemoContactChannel.chat,
      status: DemoLeadStatus.waiting,
      updatedAt: DateTime(2026, 11, 10, 12),
    ),
    DemoLead(
      id: 'DEMO-LEAD-1002',
      customerName: AppStringsCatalog02.demoCustomerTwo,
      contextLabel: AppStringsCatalog03.demoProfileTitle,
      message: AppStringsCatalog02.demoProfileLead,
      source: DemoLeadSource.profile,
      channel: DemoContactChannel.chat,
      status: DemoLeadStatus.done,
      updatedAt: DateTime(2026, 11, 9, 15),
    ),
    DemoLead(
      id: 'DEMO-SERVICE-1001',
      customerName: AppStringsCatalog02.demoCustomerOne,
      contextLabel: AppStringsCatalog02.demoServiceTitle,
      message: AppStringsCatalog02.demoServiceInquiry,
      sellerReply: AppStringsCatalog02.demoServiceReply,
      source: DemoLeadSource.profile,
      channel: DemoContactChannel.chat,
      status: DemoLeadStatus.replied,
      updatedAt: DateTime(2026, 11, 10, 13),
      isCustomerRequest: true,
    ),
  ];

  @override
  Future<List<DemoReel>> getReels() async => List.unmodifiable(_reels);

  @override
  Future<List<DemoLead>> getLeads() async => List.unmodifiable(_leads);

  @override
  Future<void> addLead(DemoLead lead) async => _leads.insert(0, lead);

  @override
  Future<void> saveLead(DemoLead lead) async {
    final index = _leads.indexWhere((item) => item.id == lead.id);
    if (index >= 0) _leads[index] = lead;
  }

  @override
  Future<void> saveReel(DemoReel reel) async {
    final index = _reels.indexWhere((item) => item.id == reel.id);
    if (index == -1) {
      _reels.insert(0, reel);
    } else {
      _reels[index] = reel;
    }
  }

  @override
  Future<void> deleteReel(String reelId) async {
    _reels.removeWhere((item) => item.id == reelId);
  }

  @override
  Future<void> updateReelStatus(String reelId, DemoReelStatus status) async {
    final index = _reels.indexWhere((item) => item.id == reelId);
    if (index == -1) return;
    _reels[index] = _reels[index].copyWith(status: status);
  }

  @override
  Future<void> updateLeadStatus(String leadId, DemoLeadStatus status) async {
    final index = _leads.indexWhere((item) => item.id == leadId);
    if (index == -1) return;
    _leads[index] = _leads[index].copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
  }
}
