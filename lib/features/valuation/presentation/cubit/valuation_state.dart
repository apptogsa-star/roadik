import 'package:equatable/equatable.dart';

abstract class ValuationState extends Equatable {
  const ValuationState();

  @override
  List<Object?> get props => [];
}

class ValuationInitial extends ValuationState {}

class ValuationUpdated extends ValuationState {
  final List<int> selectedAppraisers;

  const ValuationUpdated(this.selectedAppraisers);

  @override
  List<Object?> get props => [selectedAppraisers];
}

class ValuationMaxLimitReached extends ValuationState {
  final String message;

  const ValuationMaxLimitReached(this.message);

  @override
  List<Object?> get props => [message];
}
