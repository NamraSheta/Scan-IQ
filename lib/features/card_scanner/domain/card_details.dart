import 'package:equatable/equatable.dart';

class CardDetails extends Equatable {
  final String? cardNumber;
  final String? expiryDate;
  final String? holderName;

  const CardDetails({
    this.cardNumber,
    this.expiryDate,
    this.holderName,
  });

  bool get isValid => cardNumber != null;

  @override
  List<Object?> get props => [cardNumber, expiryDate, holderName];
}
