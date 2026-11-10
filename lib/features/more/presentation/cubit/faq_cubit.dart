import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/more_repository.dart';
import '../../data/models/faq_model.dart';

abstract class FAQState {}

class FAQInitial extends FAQState {}
class FAQLoading extends FAQState {}
class FAQLoaded extends FAQState {
  final List<FAQModel> faqs;
  FAQLoaded(this.faqs);
}
class FAQError extends FAQState {
  final String message;
  FAQError(this.message);
}

class FAQCubit extends Cubit<FAQState> {
  final MoreRepository repository;

  FAQCubit({required this.repository}) : super(FAQInitial());

  Future<void> getFaqs() async {
    emit(FAQLoading());
    final result = await repository.getFaqs();
    result.fold(
      (failure) => emit(FAQError(failure.message)),
      (faqs) => emit(FAQLoaded(faqs)),
    );
  }
}
