import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../bloc/card_scanner_bloc.dart';
import '../../domain/card_details.dart';
import 'card_result_screen.dart';
class CardScannerScreen extends StatefulWidget {
  const CardScannerScreen({Key? key}) : super(key: key);

  @override
  State<CardScannerScreen> createState() => _CardScannerScreenState();
}

class _CardScannerScreenState extends State<CardScannerScreen> {
  CameraController? _cameraController;
  final ImagePicker _picker = ImagePicker();
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    if (mounted) {
      setState(() {
        _isCameraInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    
    try {
      final image = await _cameraController!.takePicture();
      _processImage(image.path);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to capture image: \$e')),
      );
    }
  }

  Future<void> _pickGalleryImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _processImage(image.path);
    }
  }

  void _processImage(String path) {
    context.read<CardScannerBloc>().add(ProcessCardImage(path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Card'),
      ),
      body: BlocConsumer<CardScannerBloc, CardScannerState>(
        listener: (context, state) {
          if (state is CardScannerSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => CardResultScreen(cardDetails: state.cardDetails),
              ),
            );
          } else if (state is CardScannerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CardScannerLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 16),
                  Text('Processing image...', style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }

          return Stack(
            children: [
              if (_isCameraInitialized)
                SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: CameraPreview(_cameraController!),
                )
              else
                const Center(child: CircularProgressIndicator(color: AppColors.primary)),

              // Overlay
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                  child: Center(
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.85,
                      height: (MediaQuery.of(context).size.width * 0.85) * 0.63, // Credit card ratio
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Bottom controls
              Positioned(
                bottom: 40,
                left: 24,
                right: 24,
                child: Column(
                  children: [
                    CustomButton(
                      text: 'Capture',
                      icon: Icons.camera_alt,
                      onPressed: _captureImage,
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: _pickGalleryImage,
                      icon: const Icon(Icons.photo_library, color: Colors.white),
                      label: const Text(
                        'Upload from Gallery',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 16),

                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
