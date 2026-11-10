import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/more_repository.dart';
import '../../data/models/privacy_policy_model.dart';

abstract class PrivacyState {}

class PrivacyInitial extends PrivacyState {}
class PrivacyLoading extends PrivacyState {}
class PrivacyLoaded extends PrivacyState {
  final List<PrivacyPolicyModel> policies;
  PrivacyLoaded(this.policies);
}
class PrivacyError extends PrivacyState {
  final String message;
  PrivacyError(this.message);
}

class PrivacyCubit extends Cubit<PrivacyState> {
  final MoreRepository repository;

  PrivacyCubit({required this.repository}) : super(PrivacyInitial());

  Future<void> getPrivacies() async {
    emit(PrivacyLoading());
    final result = await repository.getPrivacies();
    result.fold(
      (failure) => emit(PrivacyError(failure.message)),
      (policies) => emit(PrivacyLoaded(policies)),
    );
  }
}
