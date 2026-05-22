import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../services/ocr_service.dart';
import '../../domain/bank_details.dart';
import '../../domain/passbook_parser.dart';

part 'passbook_scanner_event.dart';
part 'passbook_scanner_state.dart';

class PassbookScannerBloc extends Bloc<PassbookScannerEvent, PassbookScannerState> {
  final OcrService ocrService;

  PassbookScannerBloc({required this.ocrService}) : super(PassbookScannerInitial()) {
    on<ProcessPassbookImage>(_onProcessPassbookImage);
    on<ResetPassbookScanner>((event, emit) => emit(PassbookScannerInitial()));
  }

  Future<void> _onProcessPassbookImage(ProcessPassbookImage event, Emitter<PassbookScannerState> emit) async {
    emit(PassbookScannerLoading());
    try {
      final rawText = await ocrService.processImage(event.imagePath);
      if (rawText == null || rawText.isEmpty) {
        emit(const PassbookScannerError('Failed to read text from image.'));
        return;
      }
      
      final bankDetails = PassbookParser.parsePassbook(rawText);
      if (bankDetails.isValid) {
        emit(PassbookScannerSuccess(bankDetails));
      } else {
        emit(const PassbookScannerError('No valid passbook data found. Please try again.'));
      }
    } catch (e) {
      emit(PassbookScannerError('Error processing image: \$e'));
    }
  }
}
