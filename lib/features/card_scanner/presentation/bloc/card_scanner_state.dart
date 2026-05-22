part of 'card_scanner_bloc.dart';

abstract class CardScannerState extends Equatable {
  const CardScannerState();
  
  @override
  List<Object?> get props => [];
}

class CardScannerInitial extends CardScannerState {}

class CardScannerLoading extends CardScannerState {}

class CardScannerSuccess extends CardScannerState {
  final CardDetails cardDetails;

  const CardScannerSuccess(this.cardDetails);

  @override
  List<Object?> get props => [cardDetails];
}

class CardScannerError extends CardScannerState {
  final String message;

  const CardScannerError(this.message);

  @override
  List<Object?> get props => [message];
}
