import 'package:flutter_bloc/flutter_bloc.dart';
import 'valuation_state.dart';

class ValuationCubit extends Cubit<ValuationState> {
  ValuationCubit() : super(ValuationInitial());

  final List<int> _selectedAppraisers = [];

  List<int> get selectedAppraisers => _selectedAppraisers;

  void toggleAppraiser(int id) {
    if (_selectedAppraisers.contains(id)) {
      _selectedAppraisers.remove(id);
      emit(ValuationUpdated(List.from(_selectedAppraisers)));
    } else {
      if (_selectedAppraisers.length < 3) {
        _selectedAppraisers.add(id);
        emit(ValuationUpdated(List.from(_selectedAppraisers)));
      } else {
        emit(const ValuationMaxLimitReached('يمكنك اختيار 3 مثمنين كحد أقصى.'));
        // Re-emit the updated state so the UI stays in sync after showing the error
        emit(ValuationUpdated(List.from(_selectedAppraisers)));
      }
    }
  }

  void selectAppraiser(int id) {
    if (!_selectedAppraisers.contains(id)) {
      if (_selectedAppraisers.length < 3) {
        _selectedAppraisers.add(id);
      } else {
        _selectedAppraisers.removeLast(); // replace the last one
        _selectedAppraisers.add(id);
      }
      emit(ValuationUpdated(List.from(_selectedAppraisers)));
    }
  }
}
