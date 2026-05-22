part of 'passbook_scanner_bloc.dart';

abstract class PassbookScannerState extends Equatable {
  const PassbookScannerState();
  
  @override
  List<Object?> get props => [];
}

class PassbookScannerInitial extends PassbookScannerState {}

class PassbookScannerLoading extends PassbookScannerState {}

class PassbookScannerSuccess extends PassbookScannerState {
  final BankDetails bankDetails;

  const PassbookScannerSuccess(this.bankDetails);

  @override
  List<Object?> get props => [bankDetails];
}

class PassbookScannerError extends PassbookScannerState {
  final String message;

  const PassbookScannerError(this.message);

  @override
  List<Object?> get props => [message];
}
