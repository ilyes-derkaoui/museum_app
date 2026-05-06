import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/language_service.dart';
import '../services/api_service.dart';
import '../models/artifact.dart';
import 'artifact_detail.dart';

const Color kGold = Color(0xFFC9A84C);
const Color kDarkGreen = Color(0xFF0D1B0D);
const Color kCream = Color(0xFFF5F0E8);

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  final LanguageService _lang = LanguageService();
  MobileScannerController _controller = MobileScannerController();
  bool _torchOn = false;
  bool _scanned = false;
  bool _loading = false;
  String? _lastCode;
  List<Artifact> _allArtifacts = [];
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _lang.addListener(_rebuild);
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    // Pre-load artifacts for related suggestions
    ApiService.getArtifacts().then((list) {
      if (mounted) setState(() => _allArtifacts = list);
    });
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_rebuild);
    _controller.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_scanned || _loading) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final code = barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;

    setState(() {
      _scanned = true;
      _lastCode = code;
      _loading = true;
    });
    HapticFeedback.heavyImpact();

    // Try to find the artifact by QR code
    Future.delayed(const Duration(milliseconds: 300), () async {
      if (!mounted) return;

      // First look in cached list
      Artifact? artifact;
      try {
        artifact = _allArtifacts.firstWhere(
            (a) => a.qrCode == code || a.id.toString() == code);
      } catch (_) {}

      // If not found locally, try API lookup
      artifact ??= await ApiService.getArtifactByQr(code);

      if (!mounted) return;
      setState(() => _loading = false);

      if (artifact != null) {
        // Navigate to detail screen
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => ArtifactDetailScreen(
              artifact: artifact!,
              allArtifacts: _allArtifacts,
            ),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        ).then((_) => setState(() => _scanned = false));
      } else {
        // Show fallback dialog if artifact not found
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => _QrResultDialog(
            code: code,
            onClose: () {
              Navigator.pop(context);
              setState(() => _scanned = false);
            },
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Camera feed ──────────────────────────────
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),

          // ── Overlay UI ───────────────────────────────
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                const Spacer(),
                _buildViewfinder(),
                const SizedBox(height: 24),
                _buildSubtitle(),
                const Spacer(),
                _buildBottomBar(),
                const SizedBox(height: 40),
              ],
            ),
          ),

          // ── Loading overlay ──────────────────────────
          if (_loading)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: kGold,
                      strokeWidth: 2.5,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Chargement de l\'artefact...',
                      style: GoogleFonts.cairo(
                        color: kGold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
                border: Border.all(color: kGold.withOpacity(0.5)),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: kGold, size: 18),
            ),
          ),
          const Spacer(),
          Text(
            _lang.t('scan_title'),
            style: GoogleFonts.cairo(
              color: kGold,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          // Torch button
          GestureDetector(
            onTap: () {
              _controller.toggleTorch();
              setState(() => _torchOn = !_torchOn);
              HapticFeedback.lightImpact();
            },
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: _torchOn ? kGold.withOpacity(0.3) : Colors.black54,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _torchOn ? kGold : kGold.withOpacity(0.4),
                ),
              ),
              child: Icon(
                _torchOn ? Icons.flash_on : Icons.flash_off,
                color: _torchOn ? kGold : Colors.white60,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewfinder() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, __) {
        return Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            border: Border.all(
              color: _scanned
                  ? Colors.greenAccent
                  : kGold.withOpacity(0.7 + _pulseAnim.value * 0.3),
              width: 2.5,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (_scanned ? Colors.greenAccent : kGold)
                    .withOpacity(0.2 + _pulseAnim.value * 0.2),
                blurRadius: 20 + _pulseAnim.value * 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Corner decorations
              ..._buildCorners(_scanned ? Colors.greenAccent : kGold),
              // Center icon
              Center(
                child: _scanned
                    ? Icon(Icons.check_circle, color: Colors.greenAccent, size: 48)
                    : AnimatedOpacity(
                        opacity: 0.4 + _pulseAnim.value * 0.3,
                        duration: const Duration(milliseconds: 50),
                        child: Icon(Icons.qr_code, color: kGold, size: 48),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildCorners(Color color) {
    const double size = 20;
    const double thick = 3.0;
    final borderStyle = BoxDecoration(color: color);

    return [
      // Top-left
      Positioned(top: 0, left: 0, child: _corner(size, thick, true, true, borderStyle)),
      // Top-right
      Positioned(top: 0, right: 0, child: _corner(size, thick, true, false, borderStyle)),
      // Bottom-left
      Positioned(bottom: 0, left: 0, child: _corner(size, thick, false, true, borderStyle)),
      // Bottom-right
      Positioned(bottom: 0, right: 0, child: _corner(size, thick, false, false, borderStyle)),
    ];
  }

  Widget _corner(double size, double thick, bool top, bool left,
      BoxDecoration deco) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned(
            top: top ? 0 : null,
            bottom: top ? null : 0,
            left: 0,
            right: 0,
            child: Container(height: thick, decoration: deco),
          ),
          Positioned(
            left: left ? 0 : null,
            right: left ? null : 0,
            top: 0,
            bottom: 0,
            child: Container(width: thick, decoration: deco),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Text(
        _lang.t('scan_subtitle'),
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(
          color: Colors.white70,
          fontSize: 13,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 6, height: 6,
          decoration: BoxDecoration(
            color: kGold,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: kGold.withOpacity(0.5), blurRadius: 8)],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _lang.t('scan_title'),
          style: GoogleFonts.montserrat(
            color: kGold.withOpacity(0.7),
            fontSize: 11,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 6, height: 6,
          decoration: BoxDecoration(
            color: kGold,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: kGold.withOpacity(0.5), blurRadius: 8)],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// QR Result Dialog
// ─────────────────────────────────────────────────────────
class _QrResultDialog extends StatelessWidget {
  final String code;
  final VoidCallback onClose;

  const _QrResultDialog({required this.code, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: const Color(0xFF101F10),
          border: Border.all(color: kGold.withOpacity(0.6), width: 1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: kGold.withOpacity(0.2),
              blurRadius: 30,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.greenAccent, size: 52),
            const SizedBox(height: 16),
            Text(
              'QR Détecté',
              style: GoogleFonts.cairo(
                color: kGold,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kGold.withOpacity(0.3)),
              ),
              child: Text(
                code,
                style: const TextStyle(
                    color: Color(0xFFF5F0E8), fontSize: 13, height: 1.5),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onClose,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFC9A84C), Color(0xFFE8C97A)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Scanner à nouveau',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    color: kDarkGreen,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
