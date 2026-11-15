import '../entities/merchant_demo_models.dart';

abstract interface class MerchantDemoRepository {
  Future<List<DemoReel>> getReels();
  Future<List<DemoLead>> getLeads();
  Future<void> addLead(DemoLead lead);
  Future<void> saveLead(DemoLead lead);
  Future<void> saveReel(DemoReel reel);
  Future<void> deleteReel(String reelId);
  Future<void> updateReelStatus(String reelId, DemoReelStatus status);
  Future<void> updateLeadStatus(String leadId, DemoLeadStatus status);
}
