import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/merchant_demo_models.dart';
import '../../domain/repositories/merchant_demo_repository.dart';
import 'merchant_demo_state.dart';

class MerchantDemoCubit extends Cubit<MerchantDemoState> {
  MerchantDemoCubit({required MerchantDemoRepository repository})
    : _repository = repository,
      super(const MerchantDemoState());

  final MerchantDemoRepository _repository;

  Future<void> load() async {
    if (state.isLoading) return;
    emit(state.copyWith(isLoading: true));
    final results = await Future.wait([
      _repository.getReels(),
      _repository.getLeads(),
    ]);
    if (isClosed) return;
    emit(
      state.copyWith(
        reels: results[0] as List<DemoReel>,
        leads: results[1] as List<DemoLead>,
        isLoading: false,
        isLoaded: true,
      ),
    );
  }

  Future<void> saveReel({
    required String title,
    required String caption,
    required String topic,
    required bool publish,
    String vehicleBrand = '',
    String vehicleModel = '',
    String vehicleYear = '',
    String mileage = '',
    String generation = '',
    String price = '',
  }) async {
    final id = 'demo-reel-${DateTime.now().microsecondsSinceEpoch}';
    await _repository.saveReel(
      DemoReel(
        id: id,
        title: title,
        caption: caption,
        topic: topic,
        status: publish ? DemoReelStatus.published : DemoReelStatus.draft,
        views: 0,
        likes: 0,
        saves: 0,
        messages: 0,
        vehicleBrand: vehicleBrand.trim(),
        vehicleModel: vehicleModel.trim(),
        vehicleYear: vehicleYear.trim(),
        mileage: mileage.trim(),
        generation: generation.trim(),
        price: price.trim(),
      ),
    );
    await load();
  }

  Future<void> updateLeadStatus(String leadId, DemoLeadStatus status) async {
    await _repository.updateLeadStatus(leadId, status);
    await load();
  }

  Future<void> replyToLead({
    required DemoLead lead,
    required String reply,
  }) async {
    if (lead.status == DemoLeadStatus.done || reply.trim().isEmpty) return;
    await _repository.saveLead(
      lead.copyWith(
        sellerReply: reply.trim(),
        status: DemoLeadStatus.replied,
        updatedAt: DateTime.now(),
      ),
    );
    await load();
  }

  Future<void> addLead(DemoLead lead) async {
    await _repository.addLead(lead);
    await load();
  }

  Future<void> rateLead({
    required DemoLead lead,
    required int rating,
    required String review,
  }) async {
    await _repository.saveLead(
      lead.copyWith(rating: rating, review: review.trim()),
    );
    await load();
  }

  Future<void> updateReelDetails({
    required DemoReel reel,
    required String title,
    required String caption,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehicleYear,
    String? mileage,
    String? generation,
    String? price,
  }) async {
    await _repository.saveReel(
      reel.copyWith(
        title: title.trim(),
        caption: caption.trim(),
        vehicleBrand: vehicleBrand?.trim(),
        vehicleModel: vehicleModel?.trim(),
        vehicleYear: vehicleYear?.trim(),
        mileage: mileage?.trim(),
        generation: generation?.trim(),
        price: price?.trim(),
      ),
    );
    await load();
  }

  Future<void> updateReelStatus(String reelId, DemoReelStatus status) async {
    await _repository.updateReelStatus(reelId, status);
    await load();
  }

  Future<void> deleteReel(String reelId) async {
    await _repository.deleteReel(reelId);
    await load();
  }
}
