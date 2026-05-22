<<<<<<< HEAD
# Scan-IQ
=======
# Scan IQ

A Flutter mobile application for scanning Credit/Debit Cards and Bank Passbooks using OCR (Google ML Kit). Built with Clean Architecture, Bloc state management, and a professional fintech-inspired minimal UI.

## Features

- **Credit/Debit Card Scanner**: Extracts Card Number, Expiry Date, and Cardholder Name. Validates card numbers using a manual implementation of the Luhn algorithm. If validation fails due to obscured digits, it falls back to extracting the longest partial match so users can easily correct it. Displays results using the sleek `flutter_credit_card` package.
- **Bank Passbook Scanner**: Extracts Account Number, IFSC Code, and Account Holder Name from passbooks, automatically ignoring physical addresses and MICR codes.
- **Robust Custom Parsing**: Manual parsing algorithms that handle severe OCR mistakes (like hallucinating letters inside numbers), noisy text, and complex multi-line columnar layouts without relying on third-party parsing libraries.
- **Camera & Gallery Support**: Capture images using the device camera or upload from the gallery.
- **Debugging Utilities**: Built-in "Debug: Use Dummy Card" bypass button for quick UI testing without needing a physical card to scan.

## Architecture

The project follows a feature-based **Clean Architecture**:

- `lib/core`: Contains utilities (Luhn validator, string extensions), theming, and reusable UI widgets.
- `lib/features`: Contains isolated feature modules (`home`, `card_scanner`, `passbook_scanner`), each split into `domain` and `presentation` layers.
- `lib/services`: Contains the `ocr_service.dart` wrapper for Google ML Kit Text Recognition.

State management is handled using `flutter_bloc`.

## Parsing Logic & Algorithms

### Luhn Algorithm
Manually implemented to validate credit card numbers by doubling every second digit from right to left.

### Card Parser
- Uses regular expressions to extract 12-19 digit sequences and passes them through the Luhn validator.
- Implements a secondary fallback checking the "digit density" of individual lines to extract numbers even when OCR hallucinates letters mid-number (e.g., due to scratches).
- Normalizes common misreads like 'O' to '0' before extracting expiry dates.
- Name extraction uses heuristics to detect uppercase alphabetic strings while ignoring common card labels.

### Passbook Parser
- Extracts account numbers by looking for 10-18 digit strings near keywords like "A/C". Scans preceding and following lines to handle the unpredictable order of OCR outputs in columnar layouts.
- The IFSC code is extracted using a strict regex `[A-Z]{4}0[A-Z0-9]{6}`. 
- Name extraction looks for the label "Name" and scans adjacent lines, aggressively filtering out physical addresses using a comprehensive `ignoreWords` dictionary (e.g., ignoring "ROAD", "FLOOR", "OPP", "STATION").

## Edge Cases Handled
- Severe OCR misreads (e.g., 'S' instead of '5', 'O' instead of '0', 'l' instead of '1').
- Hallucinated letters inside sequences of numbers.
- Obscured digits (e.g., card numbers printed over shiny holograms).
- Complex passbook structures where values are printed physically above or far away from their labels.

## Setup & Execution

1. Ensure you have Flutter installed.
2. Clone this repository.
3. Run `flutter pub get` to fetch dependencies.
4. Run `flutter run` to launch the app on an emulator or physical device (Android API 21+ required for ML Kit).

## Testing

Run unit tests for the parsing logic using:
```bash
flutter test
```

## Potential Production Improvements
- **Security**: Card details should never be stored in plain text or logged. Secure storage and memory wiping would be necessary.
- **Advanced OCR**: Fine-tuning ML Kit or transitioning to custom TensorFlow Object Detection models to crop specific bounding boxes (like "Account Number") before passing them to the text recognizer.
- **Backend Validation**: Integrating BIN lookup APIs or real-time IFSC verification.
>>>>>>> eacf582 (Create a concise commit message summarizing the changes:)
