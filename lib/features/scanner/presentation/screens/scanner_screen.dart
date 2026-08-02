import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../domain/models/coupon_model.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({Key? key}) : super(key: key);

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with WidgetsBindingObserver {
  CameraController? _cameraController;
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  
  bool _isPermissionGranted = false;
  bool _isProcessing = false;
  bool _isFlashOn = false;
  String _statusMessage = "Listo para escanear";
  double _processingProgress = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestCameraPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCamera();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;

    // App pasiva o en segundo plano -> Liberar cámara
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (mounted) {
      setState(() {
        _isPermissionGranted = status.isGranted;
      });
    }
    if (status.isGranted) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras[0],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.jpeg,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Error inicializando cámara: $e");
    }
  }

  void _stopCamera() {
    _cameraController?.dispose();
    _cameraController = null;
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null) return;
    _isFlashOn = !_isFlashOn;
    await _cameraController!.setFlashMode(
      _isFlashOn ? FlashMode.torch : FlashMode.off,
    );
    setState(() {});
  }

  Future<void> _processImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _statusMessage = "Capturando imagen...";
      _processingProgress = 0.2;
    });

    try {
      final XFile rawImage = await _cameraController!.takePicture();
      
      setState(() {
        _statusMessage = "Recortando al marco...";
        _processingProgress = 0.4;
      });

      // Lógica de Recorte
      final File croppedFile = await _cropToOverlay(rawImage);

      setState(() {
        _statusMessage = "Extrayendo texto (IA)...";
        _processingProgress = 0.7;
      });

      final inputImage = InputImage.fromFile(croppedFile);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      setState(() {
        _statusMessage = "Finalizando...";
        _processingProgress = 1.0;
      });

      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        _showResultDialog(recognizedText.text);
      }
    } catch (e) {
      debugPrint("Error procesando imagen: $e");
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusMessage = "Error al procesar";
        });
      }
    }
  }

  Future<File> _cropToOverlay(XFile image) async {
    final bytes = await image.readAsBytes();
    img.Image? originalImage = img.decodeImage(bytes);

    if (originalImage == null) return File(image.path);

    // Dimensiones del visor en pantalla
    final size = MediaQuery.of(context).size;
    
    // Dimensiones del marco verde en el diseño (0.8 width, 250 height)
    const double frameWidthPercent = 0.8;
    const double frameHeight = 250.0;

    final double screenWidth = size.width;
    final double screenHeight = size.height;

    // Calcular coordenadas del marco en píxeles de pantalla
    final double frameX = (screenWidth * (1 - frameWidthPercent)) / 2;
    final double frameY = (screenHeight - frameHeight) / 2;

    // Mapear a píxeles reales de la imagen
    // La cámara suele estar en modo vertical, pero la imagen puede venir rotada.
    // Presuponemos orientación vertical (High resolution suele ser 1080x1920 aprox)
    final double scaleX = originalImage.width / screenWidth;
    final double scaleY = originalImage.height / screenHeight;

    final int cropX = (frameX * scaleX).toInt();
    final int cropY = (frameY * scaleY).toInt();
    final int cropW = (screenWidth * frameWidthPercent * scaleX).toInt();
    final int cropH = (frameHeight * scaleY).toInt();

    // Recortar
    final img.Image croppedImage = img.copyCrop(
      originalImage,
      x: cropX,
      y: cropY,
      width: cropW,
      height: cropH,
    );

    // Guardar archivo temporal
    final directory = await getTemporaryDirectory();
    final String path = '${directory.path}/cropped_scan.jpg';
    final File resultFile = File(path)..writeAsBytesSync(img.encodeJpg(croppedImage));

    return resultFile;
  }

  void _showResultDialog(String text) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, color: Colors.orange, size: 50),
            const SizedBox(height: 16),
            const Text("Texto Escaneado", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                child: Text(
                  text.isEmpty ? "No se detectó texto claro en el área del marco." : text,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Reintentar"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final box = Hive.box<CouponModel>('favorite_coupons');
                      final newId = DateTime.now().millisecondsSinceEpoch.toString();
                      final model = CouponModel(
                        id: newId,
                        title: "Cupón Escaneado",
                        storeName: "Detección IA",
                        discountPercentage: 0.0,
                        code: text.trim(),
                        originalPrice: 0.0,
                        discountedPrice: 0.0,
                        expirationDate: DateTime.now().add(const Duration(days: 30)),
                        imagePath: "",
                        isScanned: true,
                      );
                      box.put(newId, model);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Guardado en Mis Guardados > Escaneados')),
                      );
                    },
                    child: const Text("Guardar"),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isPermissionGranted) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt_outlined, color: Colors.white54, size: 80),
              const SizedBox(height: 20),
              const Text("Permiso de cámara necesario", style: TextStyle(color: Colors.white)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _requestCameraPermission,
                child: const Text("Conceder Permiso"),
              )
            ],
          ),
        ),
      );
    }

    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.orange)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Visor de Cámara
          Positioned.fill(
            child: AspectRatio(
              aspectRatio: _cameraController!.value.aspectRatio,
              child: CameraPreview(_cameraController!),
            ),
          ),

          // 2. Overlay Semitransparente con Marco Verde
          _buildScannerOverlay(),

          // 3. Indicador Superior IA
          _buildTopIndicator(),

          // 4. Card Inferior de Feedback
          _buildFeedbackCard(),
        ],
      ),
      // 5. Botón de Captura Naranja
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: FloatingActionButton(
          backgroundColor: Colors.orange[800],
          elevation: 10,
          onPressed: _isProcessing ? null : _processImage,
          child: _isProcessing 
            ? const SizedBox(
                width: 24, 
                height: 24, 
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
              ) 
            : const Icon(Icons.camera_alt, size: 30, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Stack(
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.6),
            BlendMode.srcOut,
          ),
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  backgroundBlendMode: BlendMode.dstOut,
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.8,
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
        Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.greenAccent, width: 3),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.greenAccent.withOpacity(0.2),
                  blurRadius: 15,
                  spreadRadius: 2,
                )
              ]
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopIndicator() {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange, width: 1.5),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.orange, size: 18),
                SizedBox(width: 8),
                Text(
                  "IA ACTIVA - Escáner", 
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)
                ),
              ],
            ),
          ),
          CircleAvatar(
            backgroundColor: Colors.black87,
            child: IconButton(
              icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white),
              onPressed: _toggleFlash,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFeedbackCard() {
    return Positioned(
      bottom: 120,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.85),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Text("CuponRD IA", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                Spacer(),
                Icon(Icons.memory, color: Colors.orange, size: 16),
              ],
            ),
            const SizedBox(height: 8),
            Text(_statusMessage, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _processingProgress,
                backgroundColor: Colors.white10,
                color: Colors.orange,
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
