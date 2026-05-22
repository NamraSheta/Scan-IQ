part of 'passbook_scanner_bloc.dart';

abstract class PassbookScannerEvent extends Equatable {
  const PassbookScannerEvent();

  @override
  List<Object> get props => [];
}

class ProcessPassbookImage extends PassbookScannerEvent {
  final String imagePath;

  const ProcessPassbookImage(this.imagePath);

  @override
  List<Object> get props => [imagePath];
}

class ResetPassbookScanner extends PassbookScannerEvent {}
