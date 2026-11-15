import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/merchant_flow/data/repositories/mock_merchant_demo_repository.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';

void main() {
  test('vehicle edit saves vehicle fields into the mock reel', () async {
    final cubit = MerchantDemoCubit(repository: MockMerchantDemoRepository());
    await cubit.load();
    final reel = cubit.state.reels.firstWhere(
      (item) => item.id == 'demo-reel-vehicle-01',
    );

    await cubit.updateReelDetails(
      reel: reel,
      title: reel.title,
      caption: reel.caption,
      vehicleBrand: 'Hyundai',
      vehicleModel: 'Elantra',
      vehicleYear: '2020',
      mileage: '60–100 ألف كم',
      generation: 'AD',
      price: '85000',
    );

    final updated = cubit.state.reels.firstWhere((item) => item.id == reel.id);
    expect(updated.vehicleBrand, 'Hyundai');
    expect(updated.vehicleModel, 'Elantra');
    expect(updated.vehicleYear, '2020');
    expect(updated.mileage, '60–100 ألف كم');
    expect(updated.generation, 'AD');
    expect(updated.price, '85000');
    await cubit.close();
  });
}
