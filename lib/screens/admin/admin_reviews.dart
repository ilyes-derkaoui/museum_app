import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import 'admin_dashboard.dart'; // constants

// ─────────────────────────────────────────────────────────
// ADMIN REVIEWS SCREEN — Avis visiteurs
// ─────────────────────────────────────────────────────────
class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({Key? key}) : super(key: key);

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  List<dynamic> _feedbacks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await ApiService.getFeedbacks();
    if (mounted) {
      setState(() {
        _feedbacks = data;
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
          _buildHeader(),
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator(color: kAdGold))
                : _feedbacks.isEmpty
                    ? _buildEmpty()
                    : _buildTable(),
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Avis visiteurs',
                  style: GoogleFonts.crimsonText(
                    color: kAdCream,
                    fontSize: 32,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  'Consultez les retours laissés depuis les fiches publiques exposées via QR code.',
                  style: GoogleFonts.cairo(
                    color: kAdCream.withOpacity(0.5),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          // Navigation shortcuts
          _HeaderBtn(
            icon: Icons.qr_code_2_rounded,
            label: 'Artefacts',
            onTap: () {},
          ),
          const SizedBox(width: 8),
          _HeaderBtn(
            icon: Icons.bar_chart_rounded,
            label: 'Statistiques',
            onTap: () {},
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _load,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: kAdGold.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.refresh_rounded, color: kAdGold, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: kAdDark2.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kAdGold.withOpacity(0.1), width: 0.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_outline_rounded,
                color: kAdGold.withOpacity(0.3), size: 52),
            const SizedBox(height: 16),
            Text(
              'Aucun avis',
              style: GoogleFonts.crimsonText(
                color: kAdCream.withOpacity(0.6),
                fontSize: 22,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Les visiteurs pourront déposer leur avis après un scan depuis la présentation publique.',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                color: kAdCream.withOpacity(0.35),
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // Header row
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: kAdDark2.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10)),
              border: Border.all(
                  color: kAdGold.withOpacity(0.15), width: 0.5),
            ),
            child: Row(
              children: [
                _th('#', flex: 1),
                _th('ARTEFACT', flex: 4),
                _th('NOTE', flex: 2),
                _th('MESSAGE', flex: 5),
                _th('VISITEUR', flex: 3),
                _th('DATE', flex: 3),
                _th('ACTIONS', flex: 2),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: kAdDark2.withOpacity(0.3),
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(10)),
              border: Border.all(
                  color: kAdGold.withOpacity(0.1), width: 0.5),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _feedbacks.length,
              separatorBuilder: (_, __) =>
                  Divider(color: kAdGold.withOpacity(0.08), height: 0.5),
              itemBuilder: (_, i) => _buildRow(_feedbacks[i], i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _th(String text, {int flex = 1}) => Expanded(
        flex: flex,
        child: Text(
          text,
          style: GoogleFonts.montserrat(
            color: kAdCream.withOpacity(0.35),
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      );

  Widget _buildRow(dynamic fb, int index) {
    final rating = fb['rating'] ?? fb['note'] ?? 0;
    final message = fb['message'] ?? fb['comment'] ?? '';
    final artifactName = fb['artifact']?['name'] ??
        'Artefact #${fb['artifact_id']}';
    final date = fb['created_at'] ?? fb['date'] ?? '';
    final visitor = fb['visitor_name'] ?? fb['user'] ?? 'Anonyme';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
              flex: 1,
              child: Text('${index + 1}',
                  style: GoogleFonts.montserrat(
                      color: kAdCream.withOpacity(0.35), fontSize: 12))),
          Expanded(
              flex: 4,
              child: Text(artifactName,
                  style: GoogleFonts.cairo(
                      color: kAdCream.withOpacity(0.8), fontSize: 13))),
          Expanded(
            flex: 2,
            child: Row(
              children: List.generate(5, (i) => Icon(
                i < (rating as int) ? Icons.star_rounded : Icons.star_outline_rounded,
                color: i < rating ? kAdGold : kAdCream.withOpacity(0.2),
                size: 14,
              )),
            ),
          ),
          Expanded(
              flex: 5,
              child: Text(
                message.isEmpty ? '—' : message,
                style: GoogleFonts.cairo(
                    color: kAdCream.withOpacity(0.55), fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )),
          Expanded(
              flex: 3,
              child: Text(visitor,
                  style: GoogleFonts.cairo(
                      color: kAdCream.withOpacity(0.5), fontSize: 12))),
          Expanded(
              flex: 3,
              child: Text(
                date.toString().length > 10
                    ? date.toString().substring(0, 10)
                    : date.toString(),
                style: GoogleFonts.montserrat(
                    color: kAdCream.withOpacity(0.35), fontSize: 11),
              )),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: () async {
                final ok = true; // TODO: api delete feedback
                if (ok && mounted) {
                  setState(() => _feedbacks.removeAt(index));
                }
              },
              child: Icon(Icons.delete_outline,
                  color: Colors.redAccent.withOpacity(0.6), size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _HeaderBtn(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: kAdGold.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: kAdGold.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: kAdGold, size: 15),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.cairo(
                    color: kAdGold, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
