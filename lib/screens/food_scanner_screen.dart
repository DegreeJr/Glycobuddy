// ignore_for_file: deprecated_member_use
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';

class FoodScannerScreen extends StatefulWidget {
  const FoodScannerScreen({super.key});

  @override
  _FoodScannerScreenState createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen>
    with SingleTickerProviderStateMixin {
  Uint8List? _imageBytes;
  Map<String, dynamic>? _analysisResult;
  bool _isLoading = false;
  late AnimationController _scanAnimController;
  late Animation<double> _scanAnimation;

  final ImagePicker _picker = ImagePicker();

  CameraController? _cameraController;
  List<CameraDescription>? _cameras;

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _cameraController!.initialize();
        if (mounted) setState(() {});
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _initCamera();
    _scanAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanAnimController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _scanAnimController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final fileName = pickedFile.name;
      setState(() {
        _imageBytes = bytes;
        _analysisResult = null;
      });
      _analyzeImage(bytes, fileName);
    }
  }

  Future<void> _analyzeImage(Uint8List bytes, String fileName) async {
    setState(() => _isLoading = true);
    final apiService = Provider.of<ApiService>(context, listen: false);
    try {
      final result = await apiService.scanFood(
        imageBytes: bytes,
        fileName: fileName,
        ageGroup: Provider.of<UserProvider>(context, listen: false).ageGroup,
      );
      setState(() => _analysisResult = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Camera / Image Section
            _buildViewfinderSection(),
            // Content below
            Padding(
              padding: const EdgeInsets.all(20),
              child: _isLoading
                  ? _buildLoadingState()
                  : _analysisResult != null
                      ? _buildResultSection()
                      : _buildEmptyState(),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.08),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bubble_chart, color: AppTheme.primaryColor, size: 28),
          const SizedBox(width: 8),
          Text(
            'Glycobuddy',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryColor,
              fontStyle: FontStyle.italic,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      centerTitle: true,
    );
  }

  Widget _buildViewfinderSection() {
    if (_imageBytes != null) {
      return Stack(
        children: [
          AspectRatio(
            aspectRatio: 4 / 5,
            child: Image.memory(
              _imageBytes!,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.35),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withOpacity(0.35),
                  ],
                  stops: const [0.0, 0.3, 0.6, 1.0],
                ),
              ),
            ),
          ),
          // Reset button
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () => setState(() {
                  _imageBytes = null;
                  _analysisResult = null;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.refresh, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Scan Again',
                        style: GoogleFonts.beVietnamPro(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Default camera viewfinder
    return Container(
      height: MediaQuery.of(context).size.height * 0.42,
      width: double.infinity,
      color: const Color(0xFF1A1A1A),
      child: Stack(
        children: [
          if (_cameraController != null && _cameraController!.value.isInitialized)
            Positioned.fill(
              child: ClipRect(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _cameraController!.value.previewSize?.height ?? MediaQuery.of(context).size.width,
                    height: _cameraController!.value.previewSize?.width ?? MediaQuery.of(context).size.height * 0.42,
                    child: CameraPreview(_cameraController!),
                  ),
                ),
              ),
            ),
          // Gradient overlay top & bottom
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withOpacity(0.4),
                  ],
                  stops: const [0.0, 0.35, 0.65, 1.0],
                ),
              ),
            ),
          ),
          // Top buttons
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _viewfinderIconButton(Icons.flash_on_outlined),
                _viewfinderIconButton(Icons.settings_outlined),
              ],
            ),
          ),
          // Scanning frame with animated line
          Center(
            child: SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                children: [
                  // Corner brackets
                  _cornerBracket(Alignment.topLeft),
                  _cornerBracket(Alignment.topRight),
                  _cornerBracket(Alignment.bottomLeft),
                  _cornerBracket(Alignment.bottomRight),
                  // Animated scan line
                  AnimatedBuilder(
                    animation: _scanAnimation,
                    builder: (context, child) {
                      return Positioned(
                        top: _scanAnimation.value * 210,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                AppTheme.secondaryColor.withOpacity(0.9),
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.secondaryColor.withOpacity(0.6),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // Bottom action buttons
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _captureButton(Icons.photo_library_outlined, 'Gallery',
                    () => _pickImage(ImageSource.gallery)),
                _mainCaptureButton(),
                _captureButton(Icons.camera_alt_outlined, 'Camera',
                    () => _pickImage(ImageSource.camera)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewfinderIconButton(IconData icon) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _cornerBracket(Alignment alignment) {
    return Align(
      alignment: alignment,
      child: CustomPaint(
        size: const Size(32, 32),
        painter: _CornerPainter(alignment: alignment),
      ),
    );
  }

  Widget _captureButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.beVietnamPro(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mainCaptureButton() {
    return GestureDetector(
      onTap: () async {
        if (_cameraController != null && _cameraController!.value.isInitialized) {
          try {
            final image = await _cameraController!.takePicture();
            final bytes = await image.readAsBytes();
            setState(() {
              _imageBytes = bytes;
              _analysisResult = null;
            });
            _analyzeImage(bytes, image.name);
          } catch (e) {
            debugPrint('Error taking picture: $e');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to take picture: $e')),
              );
            }
          }
        }
      },
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.6), width: 3),
        ),
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Point camera at any food, or upload from gallery to get an instant sugar analysis.',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    color: AppTheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildQuickStatGrid(),
      ],
    );
  }

  Widget _buildQuickStatGrid() {
    final ageGroup = Provider.of<UserProvider>(context).ageGroup;
    final dailyLimit = _getDailyLimit(ageGroup);
    final ageLabel = _getAgeLabel(ageGroup);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Profile',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                icon: Icons.people_outline,
                iconColor: AppTheme.secondaryColor,
                iconBgColor: AppTheme.secondaryContainer.withOpacity(0.4),
                value: ageLabel,
                label: 'Age Group',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                icon: Icons.water_drop_outlined,
                iconColor: AppTheme.primaryColor,
                iconBgColor: AppTheme.primaryFixed.withOpacity(0.5),
                value: '${dailyLimit.toStringAsFixed(0)}g',
                label: 'Daily Sugar Limit',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.beVietnamPro(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              strokeWidth: 3,
            ),
            const SizedBox(height: 16),
            Text(
              'Analyzing food...',
              style: GoogleFonts.beVietnamPro(
                fontSize: 14,
                color: AppTheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    final foodName = _analysisResult!['identified_food']?.toString() ?? 'N/A';
    final sugarContent = double.tryParse(
            _analysisResult!['estimated_sugar_g']?.toString() ?? '0') ??
        0.0;
    final percentLimit = double.tryParse(
            _analysisResult!['percent_of_daily_limit']?.toString() ?? '0') ??
        0.0;
    final safetyStatus = _analysisResult!['safety_status']?.toString() ?? '';
    final explanation = _analysisResult!['explanation']?.toString() ?? '';
    final isSafe = safetyStatus.toLowerCase() == 'safe';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main result card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border(
              left: BorderSide(
                color: isSafe ? AppTheme.secondaryColor : AppTheme.primaryColor,
                width: 4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Food info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: isSafe
                                    ? AppTheme.secondaryContainer
                                    : AppTheme.primaryFixed.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Text(
                                isSafe ? 'SAFE' : 'WARNING',
                                style: GoogleFonts.beVietnamPro(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: isSafe
                                      ? AppTheme.onSecondaryContainer
                                      : AppTheme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          foodName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.onSurface,
                            letterSpacing: -0.5,
                          ),
                        ),
                        if (explanation.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            explanation,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.beVietnamPro(
                              fontSize: 13,
                              color: AppTheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Circular sugar progress
                  _buildSugarCircle(sugarContent, percentLimit),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Bento quick stats
        Row(
          children: [
            Expanded(
              child: _resultStatCard(
                icon: Icons.local_fire_department_outlined,
                iconColor: AppTheme.tertiaryColor,
                iconBgColor: AppTheme.tertiaryContainer.withOpacity(0.2),
                value: '${sugarContent.toStringAsFixed(1)}g',
                label: 'Sugar',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _resultStatCard(
                icon: Icons.percent,
                iconColor: AppTheme.secondaryColor,
                iconBgColor: AppTheme.secondaryContainer.withOpacity(0.3),
                value: '${percentLimit.toStringAsFixed(0)}%',
                label: 'Daily Limit',
              ),
            ),
          ],
        ),
        if (explanation.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: AppTheme.primaryColor, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    explanation,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 13,
                      color: AppTheme.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSugarCircle(double sugarG, double percentLimit) {
    final clampedPercent = (percentLimit / 100).clamp(0.0, 1.0);
    return Container(
      width: 100,
      height: 100,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              value: clampedPercent,
              strokeWidth: 7,
              backgroundColor: AppTheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                clampedPercent > 0.8
                    ? AppTheme.primaryColor
                    : AppTheme.secondaryColor,
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${sugarG.toStringAsFixed(0)}g',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.onSurface,
                ),
              ),
              Text(
                'Sugar',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurfaceVariant,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultStatCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.onSurface,
            ),
          ),
          Text(
            label.toUpperCase(),
            style: GoogleFonts.beVietnamPro(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurfaceVariant,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  double _getDailyLimit(String ageGroup) {
    switch (ageGroup) {
      case 'toddler_1_3':
        return 13.0;
      case 'child_4_8':
        return 19.0;
      case 'child_9_13':
      case 'teen_14_18':
      case 'adult':
      default:
        return 25.0;
    }
  }

  String _getAgeLabel(String ageGroup) {
    switch (ageGroup) {
      case 'toddler_1_3':
        return '1–3 yrs';
      case 'child_4_8':
        return '4–8 yrs';
      case 'child_9_13':
        return '9–13 yrs';
      case 'teen_14_18':
        return '14–18 yrs';
      case 'adult':
      default:
        return 'Adult';
    }
  }
}

// Custom painter for corner scan brackets
class _CornerPainter extends CustomPainter {
  final Alignment alignment;
  _CornerPainter({required this.alignment});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const armLength = 24.0;
    final isTop = alignment == Alignment.topLeft || alignment == Alignment.topRight;
    final isLeft = alignment == Alignment.topLeft || alignment == Alignment.bottomLeft;

    final cornerX = isLeft ? 0.0 : size.width;
    final cornerY = isTop ? 0.0 : size.height;
    final hDirX = isLeft ? armLength : -armLength;
    final vDirY = isTop ? armLength : -armLength;

    canvas.drawLine(
      Offset(cornerX, cornerY),
      Offset(cornerX + hDirX, cornerY),
      paint,
    );
    canvas.drawLine(
      Offset(cornerX, cornerY),
      Offset(cornerX, cornerY + vDirY),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}