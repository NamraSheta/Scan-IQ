import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/info_row.dart';
import '../../domain/card_details.dart';
import '../bloc/card_scanner_bloc.dart';

class CardResultScreen extends StatelessWidget {
  final CardDetails cardDetails;

  const CardResultScreen({Key? key, required this.cardDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanned Result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.read<CardScannerBloc>().add(ResetCardScanner());
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CreditCardWidget(
              cardNumber: cardDetails.cardNumber ?? '',
              expiryDate: cardDetails.expiryDate ?? '',
              cardHolderName: cardDetails.holderName ?? '',
              cvvCode: '', // No CVV scanned
              showBackView: false,
              isHolderNameVisible: true,
              onCreditCardWidgetChange: (CreditCardBrand brand) {},
              // Remove validation for debugging as requested
              // isSwipeGestureEnabled: false,
              // obscureCardNumber: false,
              // obscureCardCvv: false,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Card Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 12),
                  InfoRow(
                    label: 'Card Number',
                    value: cardDetails.cardNumber ?? 'Not found',
                  ),
                  InfoRow(
                    label: 'Expiry Date',
                    value: cardDetails.expiryDate ?? 'Not found',
                  ),
                  InfoRow(
                    label: 'Holder Name',
                    value: cardDetails.holderName ?? 'Not found',
                  ),
                  InfoRow(
                    label: 'Status',
                    value: cardDetails.isValid ? 'Valid (Luhn Checked)' : 'Invalid',
                  ),
                ],
              ),
            ),
            const Spacer(),
            CustomButton(
              text: 'Scan Another Card',
              onPressed: () {
                context.read<CardScannerBloc>().add(ResetCardScanner());
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
