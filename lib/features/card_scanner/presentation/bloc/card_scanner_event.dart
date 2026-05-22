part of 'card_scanner_bloc.dart';

abstract class CardScannerEvent extends Equatable {
  const CardScannerEvent();

  @override
  List<Object> get props => [];
}

class ProcessCardImage extends CardScannerEvent {
  final String imagePath;

  const ProcessCardImage(this.imagePath);

  @override
  List<Object> get props => [imagePath];
}

class ResetCardScanner extends CardScannerEvent {}
