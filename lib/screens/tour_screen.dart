import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/language_service.dart';

const Color kGold = Color(0xFFC9A84C);
const Color kGoldLight = Color(0xFFE8C97A);
const Color kDarkGreen = Color(0xFF0D1B0D);
const Color kDarkGreen2 = Color(0xFF142214);
const Color kCream = Color(0xFFF5F0E8);

// ─────────────────────────────────────────────────────────
// TOUR SCREEN — Plan du musée + choix de visite
// ─────────────────────────────────────────────────────────
class TourScreen extends StatefulWidget {
  const TourScreen({super.key});

  @override
  State<TourScreen> createState() => _TourScreenState();
}

class _TourScreenState extends State<TourScreen>
    with SingleTickerProviderStateMixin {
  final LanguageService _lang = LanguageService();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  int _selectedFloor = 0;

  final List<_FloorData> _floors = [
    _FloorData(
      icon: Icons.meeting_room_outlined,
      rooms: ['الاستقبال والتوجيه', 'قاعة العرض المؤقت', 'المكتبة والأرشيف المفتوح'],
      color: Color(0xFF2E6B3E),
    ),
    _FloorData(
      icon: Icons.history_edu,
      rooms: ['قسم الثورة التحريرية', 'معرض الأسلحة التاريخية', 'قاعة الخرائط العسكرية'],
      color: Color(0xFF1A4A6B),
    ),
    _FloorData(
      icon: Icons.military_tech,
      rooms: ['معرض المقاومة الشعبية', 'قاعة الوثائق الحربية', 'صور وشهادات المجاهدين'],
      color: Color(0xFF6B3A1A),
    ),
    _FloorData(
      icon: Icons.archive_outlined,
      rooms: ['أرشيف الصور النادرة', 'ذاكرة الشهداء', 'المكتبة الرقمية'],
      color: Color(0xFF5A1A5A),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _lang.addListener(_rebuild);
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _animCtrl.forward();
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_rebuild);
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkGreen,
      body: Stack(
        children: [
          // Subtle background pattern
          Positioned.fill(
            child: CustomPaint(painter: _GridPainter()),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          _buildTitle(),
                          const SizedBox(height: 28),
                          _buildMuseumMap(),
                          const SizedBox(height: 28),
                          _buildFloorSelector(),
                          const SizedBox(height: 20),
                          _buildFloorDetail(),
                          const SizedBox(height: 40),
                          _buildVisitButtons(),
                          const SizedBox(height: 40),
                        ],
                      ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: kDarkGreen.withOpacity(0.9),
        border: Border(
          bottom: BorderSide(color: kGold.withOpacity(0.25), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: kDarkGreen2,
                shape: BoxShape.circle,
                border: Border.all(color: kGold.withOpacity(0.5)),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: kGold, size: 18),
            ),
          ),
          const Spacer(),
          Text(
            _lang.t('museum_map'),
            style: GoogleFonts.cairo(
              color: kGold,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          _goldDivider(),
          const SizedBox(height: 14),
          Text(
            _lang.t('choose_visit'),
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              color: kCream,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          _goldDivider(),
        ],
      ),
    );
  }

  Widget _goldDivider() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 50, height: 0.5, color: kGold.withOpacity(0.4)),
        Container(
          width: 6, height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: const BoxDecoration(color: kGold, shape: BoxShape.circle),
        ),
        Container(width: 50, height: 0.5, color: kGold.withOpacity(0.4)),
      ],
    );
  }

  // ── Interactive Museum Map ────────────────────────────
  Widget _buildMuseumMap() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kDarkGreen2,
        border: Border.all(color: kGold.withOpacity(0.3), width: 1),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: kGold.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          // Map header
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.map_outlined, color: kGold, size: 16),
              const SizedBox(width: 8),
              Text(
                _lang.t('floor_label'),
                style: GoogleFonts.montserrat(
                  color: kGold.withOpacity(0.8),
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Floors visual
          Image.asset(
            'assets/images/museum_map.png',
            fit: BoxFit.contain,
            height: 200,
            errorBuilder: (_, __, ___) => _buildFallbackMap(),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackMap() {
    // Beautiful fallback map drawn with widgets
    return SizedBox(
      height: 200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _mapFloorRow(_lang.t('floor3'), 3, const Color(0xFF5A1A5A)),
          _mapConnector(),
          _mapFloorRow(_lang.t('floor2'), 2, const Color(0xFF6B3A1A)),
          _mapConnector(),
          _mapFloorRow(_lang.t('floor1'), 1, const Color(0xFF1A4A6B)),
          _mapConnector(),
          _mapFloorRow(_lang.t('floor_ground'), 0, const Color(0xFF2E6B3E)),
        ],
      ),
    );
  }

  Widget _mapFloorRow(String label, int floor, Color color) {
    final isSelected = _selectedFloor == floor;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedFloor = floor);
        HapticFeedback.selectionClick();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 36,
        margin: EdgeInsets.symmetric(horizontal: isSelected ? 0 : 20),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.8) : color.withOpacity(0.25),
          border: Border.all(
            color: isSelected ? kGold : kGold.withOpacity(0.2),
            width: isSelected ? 1.5 : 0.5,
          ),
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.cairo(
              color: isSelected ? kGold : kCream.withOpacity(0.6),
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _mapConnector() {
    return Container(
      width: 1.5,
      height: 8,
      color: kGold.withOpacity(0.3),
    );
  }

  // ── Floor selector tabs ───────────────────────────────
  Widget _buildFloorSelector() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _floors.length,
        itemBuilder: (_, i) {
          final isSelected = _selectedFloor == i;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedFloor = i);
              HapticFeedback.selectionClick();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? kGold.withOpacity(0.2) : kDarkGreen2,
                border: Border.all(
                  color: isSelected ? kGold : kGold.withOpacity(0.2),
                  width: isSelected ? 1.5 : 0.5,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Icon(_floors[i].icon,
                      color: isSelected ? kGold : kCream.withOpacity(0.4),
                      size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'الطابق $i',
                    style: GoogleFonts.cairo(
                      color: isSelected ? kGold : kCream.withOpacity(0.5),
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFloorDetail() {
    final floor = _floors[_selectedFloor];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(_selectedFloor),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: floor.color.withOpacity(0.1),
          border: Border.all(color: floor.color.withOpacity(0.4), width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: floor.rooms.map((room) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: BoxDecoration(
                      color: kGold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      room,
                      style: GoogleFonts.cairo(
                        color: kCream.withOpacity(0.85),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Visit buttons ─────────────────────────────────────
  Widget _buildVisitButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // ── Short Visit ──────────────────────────────
          _VisitCard(
            title: _lang.t('short_visit'),
            duration: _lang.t('short_duration'),
            description: _lang.t('short_desc'),
            icon: Icons.timer_outlined,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFC9A84C), Color(0xFFE8C97A), Color(0xFFB8953A)],
            ),
            textColor: kDarkGreen,
            onTap: () {
              HapticFeedback.mediumImpact();
              _showVisitConfirm(
                _lang.t('short_visit'),
                _lang.t('short_duration'),
                isShort: true,
              );
            },
          ),
          const SizedBox(height: 16),
          // ── Long Visit ───────────────────────────────
          _VisitCard(
            title: _lang.t('long_visit'),
            duration: _lang.t('long_duration'),
            description: _lang.t('long_desc'),
            icon: Icons.explore_outlined,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                kDarkGreen2,
                const Color(0xFF1E3A1E),
                kDarkGreen2,
              ],
            ),
            textColor: kGold,
            borderColor: kGold,
            onTap: () {
              HapticFeedback.mediumImpact();
              _showVisitConfirm(
                _lang.t('long_visit'),
                _lang.t('long_duration'),
                isShort: false,
              );
            },
          ),
        ],
      ),
    );
  }

  void _showVisitConfirm(String type, String duration, {required bool isShort}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: Color(0xFF142214),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: kGold.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Icon(
              isShort ? Icons.timer : Icons.explore,
              color: kGold,
              size: 44,
            ),
            const SizedBox(height: 16),
            Text(
              type,
              style: GoogleFonts.cairo(
                  color: kGold, fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              duration,
              style: GoogleFonts.cairo(
                  color: kCream.withOpacity(0.6), fontSize: 14),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFC9A84C), Color(0xFFE8C97A)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isShort
                      ? _lang.t('start_short')
                      : _lang.t('start_long'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    color: kDarkGreen,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// VISIT CARD
// ─────────────────────────────────────────────────────────
class _VisitCard extends StatefulWidget {
  final String title;
  final String duration;
  final String description;
  final IconData icon;
  final Gradient gradient;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onTap;

  const _VisitCard({
    required this.title,
    required this.duration,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.textColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  State<_VisitCard> createState() => _VisitCardState();
}

class _VisitCardState extends State<_VisitCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.97)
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
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(12),
            border: widget.borderColor != null
                ? Border.all(color: widget.borderColor!, width: 1)
                : null,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFC9A84C).withOpacity(0.15),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: widget.textColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: widget.textColor.withOpacity(0.3), width: 1),
                ),
                child: Icon(widget.icon, color: widget.textColor, size: 26),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: GoogleFonts.cairo(
                        color: widget.textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.duration,
                      style: GoogleFonts.montserrat(
                        color: widget.textColor.withOpacity(0.75),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.description,
                      style: GoogleFonts.cairo(
                        color: widget.textColor.withOpacity(0.65),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: widget.textColor.withOpacity(0.5),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Floor data model
// ─────────────────────────────────────────────────────────
class _FloorData {
  final IconData icon;
  final List<String> rooms;
  final Color color;

  _FloorData({required this.icon, required this.rooms, required this.color});
}

// ─────────────────────────────────────────────────────────
// Background grid painter
// ─────────────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFC9A84C).withOpacity(0.04)
      ..strokeWidth = 0.5;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
