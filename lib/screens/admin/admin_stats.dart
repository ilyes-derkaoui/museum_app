import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import 'admin_dashboard.dart'; // constants

// ─────────────────────────────────────────────────────────
// ADMIN STATS SCREEN — Tableau de bord
// ─────────────────────────────────────────────────────────
class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({Key? key}) : super(key: key);

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  Map<String, dynamic> _stats = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final data = await ApiService.getStats();
    if (mounted) {
      setState(() {
        _stats = data;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kAdDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Page header ──────────────────────────────
          _buildHeader(),

          // ── Body ─────────────────────────────────────
          Expanded(
            child: _loading
                ? _buildLoader()
                : _error != null
                    ? _buildError()
                    : _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 16),
      decoration: BoxDecoration(
        border: Border(
          bottom:
              BorderSide(color: kAdGold.withOpacity(0.15), width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Tableau de bord',
                style: GoogleFonts.crimsonText(
                  color: kAdCream,
                  fontSize: 32,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _loadStats,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: kAdGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: kAdGold.withOpacity(0.3)),
                  ),
                  child: Icon(Icons.refresh_rounded,
                      color: kAdGold, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Vue d\'ensemble des consultations, des avis et de l\'activité autour des expositions numériques.',
            style: GoogleFonts.cairo(
              color: kAdCream.withOpacity(0.5),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: kAdGold),
          const SizedBox(height: 16),
          Text('Chargement...',
              style: GoogleFonts.cairo(color: kAdCream.withOpacity(0.5))),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded, color: kAdGold.withOpacity(0.5), size: 48),
          const SizedBox(height: 12),
          Text('Impossible de charger les statistiques',
              style: GoogleFonts.cairo(color: kAdCream.withOpacity(0.6))),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _loadStats,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: kAdGold.withOpacity(0.4)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('Réessayer',
                  style: GoogleFonts.cairo(color: kAdGold, fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final totalScans = _stats['total_scans'] ?? 0;
    final artifacts = _stats['artifacts_count'] ?? 7;
    final artifacts3d = _stats['artifacts_3d_count'] ?? 5;
    final avgRating = _stats['avg_rating'];
    final monthlyActivity =
        (_stats['monthly_activity'] as List?)?.cast<Map>() ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // ── KPI Cards row ────────────────────────────
          Row(
            children: [
              _KpiCard(
                icon: Icons.monitor_outlined,
                value: artifacts.toString(),
                label: 'Artefacts référencés',
              ),
              const SizedBox(width: 16),
              _KpiCard(
                icon: Icons.qr_code_scanner_rounded,
                value: totalScans.toString(),
                label: 'Scans QR (consultations)',
                highlight: true,
              ),
              const SizedBox(width: 16),
              _KpiCard(
                icon: Icons.view_in_ar_outlined,
                value: artifacts3d.toString(),
                label: 'Fiches avec modèle 3D',
              ),
              const SizedBox(width: 16),
              _KpiCard(
                icon: Icons.star_outline_rounded,
                value: avgRating != null
                    ? double.tryParse(avgRating.toString())!
                        .toStringAsFixed(1)
                    : '—',
                label: 'Note moyenne',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Charts row ────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Reviews distribution (left)
              Expanded(
                flex: 4,
                child: _ChartCard(
                  title: 'RÉPARTITION DES AVIS',
                  subtitle: 'Notes visiteurs (1 à 5)',
                  child: monthlyActivity.isEmpty
                      ? _EmptyState(
                          message:
                              'Aucun avis enregistré — le graphique s\'affichera dès la première notation.')
                      : _SimpleBarChart(
                          data: monthlyActivity,
                          labelKey: 'month',
                          valueKey: 'count',
                        ),
                ),
              ),
              const SizedBox(width: 16),
              // QR Scans over 12 months (right)
              Expanded(
                flex: 6,
                child: _ChartCard(
                  title: 'ÉVOLUTION DES SCANS',
                  subtitle: 'Consultations QR sur 12 mois',
                  child: monthlyActivity.isEmpty
                      ? _buildFakeLineChart()
                      : _SimpleLineChart(data: monthlyActivity),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Top artifacts ─────────────────────────────
          _buildTopArtifactsSection(),
        ],
      ),
    );
  }

  Widget _buildFakeLineChart() {
    // Demo chart when no data
    final points = [0.0, 0.0, 0.0, 0.02, 0.05, 0.08, 0.1, 0.12, 0.15, 0.25, 0.5, 1.0];
    return SizedBox(
      height: 160,
      child: CustomPaint(
        painter: _LineChartPainter(points: points),
        child: const SizedBox.expand(),
      ),
    );
  }

  Widget _buildTopArtifactsSection() {
    final top = (_stats['top_artifacts'] as List?)?.cast<Map>() ?? [];
    if (top.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kAdDark2.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kAdGold.withOpacity(0.15), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOP ARTEFACTS SCANNÉS',
            style: GoogleFonts.montserrat(
              color: kAdGold.withOpacity(0.7),
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          ...top.take(5).toList().asMap().entries.map((e) {
            final item = e.value;
            final rank = e.key + 1;
            final name = item['artifact']?['name'] ?? 'Artefact #${item['artifact_id']}';
            final count = item['scan_count'] ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: rank == 1
                          ? kAdGold.withOpacity(0.2)
                          : kAdDark3.withOpacity(0.5),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: rank == 1
                              ? kAdGold
                              : kAdCream.withOpacity(0.2)),
                    ),
                    child: Center(
                      child: Text('$rank',
                          style: GoogleFonts.montserrat(
                            color: rank == 1 ? kAdGold : kAdCream.withOpacity(0.5),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          )),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(name,
                        style: GoogleFonts.cairo(
                            color: kAdCream.withOpacity(0.85), fontSize: 13)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: kAdGold.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('$count scans',
                        style: GoogleFonts.montserrat(
                          color: kAdGold,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        )),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// KPI CARD
// ─────────────────────────────────────────────────────────
class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool highlight;

  const _KpiCard({
    required this.icon,
    required this.value,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: kAdDark2.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlight ? kAdGold.withOpacity(0.4) : kAdGold.withOpacity(0.12),
            width: highlight ? 0.8 : 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                color: kAdGold.withOpacity(0.7),
                size: 20),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.montserrat(
                color: highlight ? kAdGoldLight : kAdCream,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.cairo(
                color: kAdCream.withOpacity(0.5),
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// CHART CARD WRAPPER
// ─────────────────────────────────────────────────────────
class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kAdDark2.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kAdGold.withOpacity(0.12), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              color: kAdGold.withOpacity(0.7),
              fontSize: 9,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.crimsonText(
              color: kAdGoldLight,
              fontSize: 18,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// EMPTY STATE
// ─────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      alignment: Alignment.center,
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(
          color: kAdCream.withOpacity(0.35),
          fontSize: 12,
          fontStyle: FontStyle.italic,
          height: 1.6,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// SIMPLE LINE CHART (custom painter)
// ─────────────────────────────────────────────────────────
class _SimpleLineChart extends StatelessWidget {
  final List<Map> data;
  const _SimpleLineChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox(height: 160);
    final max =
        data.map((d) => (d['count'] as num).toDouble()).reduce((a, b) => a > b ? a : b);
    final points = data
        .map((d) => (d['count'] as num).toDouble() / (max == 0 ? 1 : max))
        .toList();
    return SizedBox(
      height: 160,
      child: CustomPaint(
        painter: _LineChartPainter(points: points),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _SimpleBarChart extends StatelessWidget {
  final List<Map> data;
  final String labelKey;
  final String valueKey;
  const _SimpleBarChart(
      {required this.data,
      required this.labelKey,
      required this.valueKey});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox(height: 120);
    final max = data
        .map((d) => (d[valueKey] as num).toDouble())
        .reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((d) {
          final val = (d[valueKey] as num).toDouble();
          final ratio = max == 0 ? 0.0 : val / max;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: 80 * ratio,
                    decoration: BoxDecoration(
                      color: kAdGold.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    d[labelKey].toString(),
                    style: TextStyle(
                      color: kAdCream.withOpacity(0.4),
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// LINE CHART PAINTER
// ─────────────────────────────────────────────────────────
class _LineChartPainter extends CustomPainter {
  final List<double> points;
  _LineChartPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFC9A84C).withOpacity(0.08)
      ..strokeWidth = 0.5;
    for (int i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Line path
    final path = Path();
    final fillPath = Path();
    final n = points.length;

    for (int i = 0; i < n; i++) {
      final x = i * size.width / (n - 1);
      final y = size.height * (1 - points[i]);
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Fill gradient
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFC9A84C).withOpacity(0.3),
          const Color(0xFFC9A84C).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    // Line
    final linePaint = Paint()
      ..color = const Color(0xFFC9A84C)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    // Dots
    final dotPaint = Paint()..color = const Color(0xFFC9A84C);
    for (int i = 0; i < n; i++) {
      final x = i * size.width / (n - 1);
      final y = size.height * (1 - points[i]);
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter old) => old.points != points;
}
