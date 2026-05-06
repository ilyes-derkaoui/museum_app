import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/language_service.dart';
import 'scanner.dart';
import 'tour_screen.dart';
import 'admin_login.dart';
import 'chatbot_screen.dart';

// ─────────────────────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────────────────────
const Color kGold = Color(0xFFC9A84C);
const Color kGoldLight = Color(0xFFE8C97A);
const Color kDarkGreen = Color(0xFF0D1B0D);
const Color kDarkGreen2 = Color(0xFF142214);
const Color kCream = Color(0xFFF5F0E8);
const Color kOverlay = Color(0xAA000000);

// ─────────────────────────────────────────────────────────
// HOME SCREEN
// ─────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final LanguageService _lang = LanguageService();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _langMenuOpen = false;

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Language selector overlay ─────────────────────────
  void _toggleLangMenu() {
    setState(() => _langMenuOpen = !_langMenuOpen);
    HapticFeedback.lightImpact();
  }

  String get _currentShort {
    return LanguageService.languages
        .firstWhere((l) => l['code'] == _lang.currentLang,
            orElse: () => LanguageService.languages[0])['short']!;
  }

  // ── Helpers ───────────────────────────────────────────
  bool _hasAsset(String path) {
    try {
      return true; // We'll handle gracefully in Image widget
    } catch (_) {
      return false;
    }
  }

  Widget _logoLeft() {
    return _buildLogoImage('assets/images/logo_gauche.png', 44);
  }

  Widget _logoRight() {
    return _buildLogoImage('assets/images/logo_droite.png', 44);
  }

  Widget _buildLogoImage(String path, double size) {
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: kGold, width: 1.5),
        ),
        child: Icon(Icons.shield_outlined, color: kGold, size: size * 0.55),
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isRTL = _lang.isRTL;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: kDarkGreen,
      body: Stack(
        children: [
          // ── HERO / Background ───────────────────────
          _buildHero(size),

          // ── CONTENT overlay ─────────────────────────
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(isRTL),
                const Spacer(),
                _buildHeroContent(isRTL),
                const SizedBox(height: 60),
              ],
            ),
          ),

          // ── Language dropdown ────────────────────────
          if (_langMenuOpen) _buildLangOverlay(),

          // ── Dismiss tap ─────────────────────────────
          if (_langMenuOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _langMenuOpen = false),
                behavior: HitTestBehavior.opaque,
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),

          // ── Chatbot FAB ────────────────────────────
          Positioned(
            bottom: 20,
            left: 16,
            child: ChatbotFab(),
          ),

          // ── Hidden admin button ──────────────────────
          // Only the administrator knows this is here
          Positioned(
            bottom: 20,
            right: 16,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const AdminLoginScreen(),
                    transitionsBuilder: (_, anim, __, child) =>
                        FadeTransition(opacity: anim, child: child),
                  ),
                );
              },
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: kGold.withOpacity(0.10),
                    width: 0.5,
                  ),
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: kGold.withOpacity(0.10),
                  size: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── HERO background ──────────────────────────────────
  Widget _buildHero(Size size) {
    return Positioned.fill(
      child: Stack(
        children: [
          // Background image
          Image.asset(
            'assets/images/background.jpg',
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0A130A), Color(0xFF1A2E1A), Color(0xFF0D1B0D)],
                ),
              ),
            ),
          ),
          // Dark overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xCC0A130A),
                  Color(0x88000000),
                  Color(0xDD000000),
                ],
                stops: [0.0, 0.4, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── TOP BAR ──────────────────────────────────────────
  Widget _buildTopBar(bool isRTL) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: kDarkGreen.withOpacity(0.85),
        border: Border(
          bottom: BorderSide(color: kGold.withOpacity(0.3), width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left logo + text
          Row(
            children: [
              _logoLeft(),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: isRTL
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    _lang.t('ministry'),
                    style: GoogleFonts.cairo(
                      fontSize: 8,
                      color: kCream.withOpacity(0.85),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  Text(
                    'MINISTÈRE DE LA\nDÉFENSE NATIONALE',
                    style: TextStyle(
                      fontSize: 6,
                      color: kCream.withOpacity(0.5),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Language button — CENTER
          _buildLangButton(),
          // Right logo + text
          Row(
            children: [
              Column(
                crossAxisAlignment: isRTL
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                children: [
                  Text(
                    _lang.t('direction'),
                    style: GoogleFonts.cairo(
                      fontSize: 8,
                      color: kCream.withOpacity(0.85),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'DIRECTION DE L\'INFORMATION\nET DE LA COMMUNICATION',
                    style: TextStyle(
                      fontSize: 6,
                      color: Color(0x88F5F0E8),
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
              const SizedBox(width: 8),
              _logoRight(),
            ],
          ),
        ],
      ),
    );
  }

  // ── Language button ───────────────────────────────────
  Widget _buildLangButton() {
    return GestureDetector(
      onTap: _toggleLangMenu,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: _langMenuOpen
              ? kGold.withOpacity(0.2)
              : kDarkGreen2.withOpacity(0.6),
          border: Border.all(
            color: _langMenuOpen ? kGold : kGold.withOpacity(0.5),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language, color: kGold, size: 14),
            const SizedBox(width: 6),
            Text(
              _currentShort,
              style: GoogleFonts.montserrat(
                color: kGold,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 4),
            AnimatedRotation(
              turns: _langMenuOpen ? 0.5 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(Icons.keyboard_arrow_down, color: kGold, size: 14),
            ),
          ],
        ),
      ),
    );
  }

  // ── Language dropdown overlay ─────────────────────────
  Widget _buildLangOverlay() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 70,
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 200,
            decoration: BoxDecoration(
              color: const Color(0xFF101F10),
              border: Border.all(color: kGold.withOpacity(0.5), width: 1),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.6),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              children: LanguageService.languages.map((lang) {
                final isSelected = lang['code'] == _lang.currentLang;
                return InkWell(
                  onTap: () {
                    _lang.setLanguage(lang['code']!);
                    setState(() => _langMenuOpen = false);
                    HapticFeedback.selectionClick();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? kGold.withOpacity(0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          lang['flag']!,
                          style: const TextStyle(fontSize: 13, letterSpacing: 1),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            lang['label']!,
                            style: GoogleFonts.cairo(
                              color:
                                  isSelected ? kGold : kCream.withOpacity(0.85),
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        Text(
                          lang['short']!,
                          style: TextStyle(
                            color: kGold.withOpacity(0.6),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  // ── HERO CONTENT ─────────────────────────────────────
  Widget _buildHeroContent(bool isRTL) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              // Golden divider top
              _goldDivider(),
              const SizedBox(height: 18),

              // République
              Text(
                _lang.t('republic'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  color: kGold.withOpacity(0.75),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              // Main title
              Text(
                _lang.t('app_title'),
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                  color: kGold,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.8),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Golden divider bottom
              _goldDivider(),
              const SizedBox(height: 18),

              // Subtitle
              Text(
                _lang.t('subtitle'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  color: kCream.withOpacity(0.80),
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  height: 1.7,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 44),

              // ── QR Button ──────────────────────────
              _buildQrButton(),
              const SizedBox(height: 16),

              // ── Start Visit Button ─────────────────
              _buildVisitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _goldDivider() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 60, height: 0.5, color: kGold.withOpacity(0.5)),
        Container(
          width: 6, height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: kGold,
            shape: BoxShape.circle,
          ),
        ),
        Container(width: 60, height: 0.5, color: kGold.withOpacity(0.5)),
      ],
    );
  }

  Widget _buildQrButton() {
    return _PressableButton(
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const ScannerScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFC9A84C), Color(0xFFE8C97A), Color(0xFFC9A84C)],
          ),
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: kGold.withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.qr_code_scanner, color: Color(0xFF0D1B0D), size: 22),
            const SizedBox(width: 10),
            Text(
              _lang.t('scan_qr'),
              style: GoogleFonts.montserrat(
                color: const Color(0xFF0D1B0D),
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitButton() {
    return _PressableButton(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const TourScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: kCream.withOpacity(0.7), width: 1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.explore_outlined, color: kCream.withOpacity(0.9), size: 22),
            const SizedBox(width: 10),
            Text(
              _lang.t('start_visit'),
              style: GoogleFonts.montserrat(
                color: kCream,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// PRESSABLE BUTTON — Tap animation
// ─────────────────────────────────────────────────────────
class _PressableButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _PressableButton({required this.child, required this.onTap});

  @override
  State<_PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<_PressableButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
