import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/info_row.dart';
import '../../domain/bank_details.dart';
import '../bloc/passbook_scanner_bloc.dart';

class PassbookResultScreen extends StatelessWidget {
  final BankDetails bankDetails;

  const PassbookResultScreen({Key? key, required this.bankDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanned Result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.read<PassbookScannerBloc>().add(ResetPassbookScanner());
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    'Passbook Scanned Successfully',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 12),
                  InfoRow(
                    label: 'Account Name',
                    value: bankDetails.accountHolderName ?? 'Not found',
                  ),
                  InfoRow(
                    label: 'Account Number',
                    value: bankDetails.accountNumber ?? 'Not found',
                  ),
                  InfoRow(
                    label: 'IFSC Code',
                    value: bankDetails.ifscCode ?? 'Not found',
                  ),
                ],
              ),
            ),
            const Spacer(),
            CustomButton(
              text: 'Scan Another Passbook',
              onPressed: () {
                context.read<PassbookScannerBloc>().add(ResetPassbookScanner());
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
