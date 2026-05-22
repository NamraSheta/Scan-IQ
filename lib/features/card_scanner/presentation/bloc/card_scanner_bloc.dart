import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../services/ocr_service.dart';
import '../../domain/card_details.dart';
import '../../domain/card_parser.dart';

part 'card_scanner_event.dart';
part 'card_scanner_state.dart';

class CardScannerBloc extends Bloc<CardScannerEvent, CardScannerState> {
  final OcrService ocrService;

  CardScannerBloc({required this.ocrService}) : super(CardScannerInitial()) {
    on<ProcessCardImage>(_onProcessCardImage);
    on<ResetCardScanner>((event, emit) => emit(CardScannerInitial()));
  }

  Future<void> _onProcessCardImage(ProcessCardImage event, Emitter<CardScannerState> emit) async {
    emit(CardScannerLoading());
    try {
      final rawText = await ocrService.processImage(event.imagePath);
      print('Raw Text: $rawText');
      if (rawText == null || rawText.isEmpty) {
        emit(const CardScannerError('Failed to read text from image.'));
        return;
      }
      
      final cardDetails = CardParser.parseCard(rawText);
      if (cardDetails.isValid) {
        print('Card Details: $cardDetails');
        emit(CardScannerSuccess(cardDetails));
      } else {
        emit(const CardScannerError('No valid card data found. Please try again.'));
      }
    } catch (e) {
      emit(CardScannerError('Error processing image: \$e'));
    }
  }
}
