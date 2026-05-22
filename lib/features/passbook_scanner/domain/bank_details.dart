import 'package:equatable/equatable.dart';

class BankDetails extends Equatable {
  final String? accountHolderName;
  final String? accountNumber;
  final String? ifscCode;

  const BankDetails({
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
  });

  bool get isValid => accountNumber != null || ifscCode != null;

  @override
  List<Object?> get props => [accountHolderName, accountNumber, ifscCode];
}
