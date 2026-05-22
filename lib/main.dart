import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'features/card_scanner/presentation/bloc/card_scanner_bloc.dart';
import 'features/home/home_screen.dart';
import 'features/passbook_scanner/presentation/bloc/passbook_scanner_bloc.dart';
import 'services/ocr_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ScanIqApp());
}

class ScanIqApp extends StatelessWidget {
  const ScanIqApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<OcrService>(
          create: (_) => OcrService(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<CardScannerBloc>(
            create: (context) => CardScannerBloc(
              ocrService: context.read<OcrService>(),
            ),
          ),
          BlocProvider<PassbookScannerBloc>(
            create: (context) => PassbookScannerBloc(
              ocrService: context.read<OcrService>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'Scan IQ',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
