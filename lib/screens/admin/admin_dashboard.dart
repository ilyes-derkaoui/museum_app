import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import 'admin_artifacts.dart';
import 'admin_stats.dart';
import 'admin_reviews.dart';

// ─────────────────────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────────────────────
const Color kAdGold = Color(0xFFC9A84C);
const Color kAdGoldLight = Color(0xFFE8C97A);
const Color kAdDark = Color(0xFF0D1B0D);
const Color kAdDark2 = Color(0xFF142214);
const Color kAdDark3 = Color(0xFF1A2E1A);
const Color kAdCream = Color(0xFFF5F0E8);

// ─────────────────────────────────────────────────────────
// ADMIN DASHBOARD — Shell with side nav
// ─────────────────────────────────────────────────────────
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.bar_chart_rounded, label: 'Statistiques'),
    _NavItem(icon: Icons.qr_code_2_rounded, label: 'Fiches & QR'),
    _NavItem(icon: Icons.star_outline_rounded, label: 'Avis visiteurs'),
  ];

  final List<Widget> _screens = const [
    AdminStatsScreen(),
    AdminArtifactsScreen(),
    AdminReviewsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAdDark,
      body: Row(
        children: [
          // ── Side navigation ─────────────────────────────
          _buildSideNav(),

          // ── Content area ─────────────────────────────────
          Expanded(
            child: _screens[_selectedIndex],
          ),
        ],
      ),
    );
  }

  Widget _buildSideNav() {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: kAdDark2,
        border: Border(
          right: BorderSide(color: kAdGold.withOpacity(0.15), width: 0.5),
        ),
      ),
      child: Column(
        children: [
          // ── Logo header ────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: kAdGold.withOpacity(0.15), width: 0.5),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    border: Border.all(color: kAdGold, width: 1.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.shield_outlined, color: kAdGold, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  'MUSÉE MILITAIRE\nNATIONAL',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    color: kAdGold,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    height: 1.6,
                  ),
                ),
                Text(
                  'ADMINISTRATION',
                  style: TextStyle(
                    color: kAdCream.withOpacity(0.35),
                    fontSize: 7,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'المتحف المركزي للجيش',
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.amiri(
                    color: kAdGold.withOpacity(0.65),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── MENU PRINCIPAL label ───────────────────────
          _sectionLabel('MENU PRINCIPAL'),
          const SizedBox(height: 6),

          // Statistiques
          _buildNavTile(0, Icons.bar_chart_rounded, 'Statistiques'),

          const SizedBox(height: 16),
          _sectionLabel('ARTEFACTS'),
          const SizedBox(height: 6),

          // Fiches & QR
          _buildNavTile(1, Icons.qr_code_2_rounded, 'Fiches & QR'),
          // Avis visiteurs
          _buildNavTile(2, Icons.star_outline_rounded, 'Avis visiteurs'),

          const SizedBox(height: 16),
          _sectionLabel('NAVIGATION'),
          const SizedBox(height: 6),

          // Site public
          _buildActionTile(
            icon: Icons.home_outlined,
            label: 'Site public',
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),

          const Spacer(),

          // ── Admin user card ────────────────────────────
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kAdDark3.withOpacity(0.5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kAdGold.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: kAdGold.withOpacity(0.2),
                  radius: 16,
                  child: Text('A',
                      style: GoogleFonts.montserrat(
                          color: kAdGold,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Administrateur',
                          style: GoogleFonts.cairo(
                            color: kAdCream,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          )),
                      Text('Administrateur',
                          style: GoogleFonts.cairo(
                            color: kAdCream.withOpacity(0.4),
                            fontSize: 10,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Logout
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              ApiService.clearAdminToken();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 20),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: kAdGold.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout, color: kAdGold.withOpacity(0.7), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Déconnexion',
                    style: GoogleFonts.cairo(
                      color: kAdGold.withOpacity(0.7),
                      fontSize: 12,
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

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        text,
        style: TextStyle(
          color: kAdCream.withOpacity(0.3),
          fontSize: 9,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildNavTile(int index, IconData icon, String label) {
    final selected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kAdGold.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: selected
              ? Border.all(color: kAdGold.withOpacity(0.25), width: 0.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? kAdGold : kAdCream.withOpacity(0.5),
              size: 17,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.cairo(
                  color: selected ? kAdGold : kAdCream.withOpacity(0.55),
                  fontSize: 12,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: kAdCream.withOpacity(0.5), size: 17),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.cairo(
                color: kAdCream.withOpacity(0.55),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// NAV ITEM MODEL
// ─────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
