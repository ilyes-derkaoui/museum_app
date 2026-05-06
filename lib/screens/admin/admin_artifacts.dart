import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/artifact.dart';
import '../../services/api_service.dart';
import 'admin_dashboard.dart'; // constants
import 'admin_add_artifact.dart';

// ─────────────────────────────────────────────────────────
// ADMIN ARTIFACTS SCREEN — Fiches & QR
// ─────────────────────────────────────────────────────────
class AdminArtifactsScreen extends StatefulWidget {
  const AdminArtifactsScreen({Key? key}) : super(key: key);

  @override
  State<AdminArtifactsScreen> createState() => _AdminArtifactsScreenState();
}

class _AdminArtifactsScreenState extends State<AdminArtifactsScreen> {
  List<Artifact> _artifacts = [];
  List<Artifact> _filtered = [];
  bool _loading = true;
  String _search = '';
  String _selectedCat = 'Tous';

  // Category filter chips
  static const _categories = [
    'Tous',
    'Antiquités',
    'Armes historiques',
    'Documents militaires',
    'Figures historiques',
    'Islamic Art',
    'Médailles & distinctions',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await ApiService.getArtifacts();
    if (mounted) {
      setState(() {
        _artifacts = list;
        _filtered = list;
        _loading = false;
      });
    }
  }

  void _applyFilter() {
    setState(() {
      _filtered = _artifacts.where((a) {
        final matchSearch = _search.isEmpty ||
            a.name.toLowerCase().contains(_search.toLowerCase()) ||
            a.qrCode.toLowerCase().contains(_search.toLowerCase());
        final matchCat = _selectedCat == 'Tous' ||
            (a.categoryName?.toLowerCase() ==
                _selectedCat.toLowerCase());
        return matchSearch && matchCat;
      }).toList();
    });
  }

  Future<void> _delete(Artifact artifact) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kAdDark2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: kAdGold.withOpacity(0.3)),
        ),
        title: Text(
          'Supprimer l\'artefact ?',
          style: GoogleFonts.cairo(color: kAdCream, fontSize: 16),
        ),
        content: Text(
          'Cette action est irréversible. Voulez-vous supprimer « ${artifact.name} » ?',
          style: GoogleFonts.cairo(color: kAdCream.withOpacity(0.7), fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler',
                style: GoogleFonts.cairo(color: kAdCream.withOpacity(0.6))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer',
                style: GoogleFonts.cairo(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final ok = await ApiService.deleteArtifact(artifact.id);
      if (ok && mounted) {
        HapticFeedback.mediumImpact();
        setState(() {
          _artifacts.removeWhere((a) => a.id == artifact.id);
          _filtered.removeWhere((a) => a.id == artifact.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Artefact supprimé',
                style: GoogleFonts.cairo(color: kAdDark)),
            backgroundColor: kAdGold,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    }
  }

  void _openAddArtifact() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const AdminAddArtifactScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
      ),
    ).then((_) => _load());
  }

  void _openEdit(Artifact artifact) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            AdminAddArtifactScreen(existingArtifact: artifact),
        transitionsBuilder: (_, anim, __, child) =>
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
      ),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kAdDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildCategoryChips(),
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator(color: kAdGold))
                : _filtered.isEmpty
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
          bottom: BorderSide(color: kAdGold.withOpacity(0.15), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Artefacts',
                      style: GoogleFonts.crimsonText(
                        color: kAdCream,
                        fontSize: 32,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: kAdGold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_artifacts.length}',
                        style: GoogleFonts.montserrat(
                          color: kAdGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Gérez les fiches, les traductions et les codes QR à imprimer sur les vitrines.',
                  style: GoogleFonts.cairo(
                    color: kAdCream.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Search field
          SizedBox(
            width: 200,
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: kAdDark2.withOpacity(0.8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kAdGold.withOpacity(0.2)),
              ),
              child: TextField(
                onChanged: (v) {
                  _search = v;
                  _applyFilter();
                },
                style: GoogleFonts.cairo(color: kAdCream, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Rechercher...',
                  hintStyle: GoogleFonts.cairo(
                      color: kAdCream.withOpacity(0.3), fontSize: 13),
                  prefixIcon: Icon(Icons.search,
                      color: kAdGold.withOpacity(0.5), size: 18),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // + Nouvel artefact
          GestureDetector(
            onTap: _openAddArtifact,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: kAdGold,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: kAdGold.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.add, color: kAdDark, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Nouvel artefact',
                    style: GoogleFonts.montserrat(
                      color: kAdDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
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

  Widget _buildCategoryChips() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: kAdGold.withOpacity(0.1), width: 0.5),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _categories.map((cat) {
            final sel = cat == _selectedCat;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedCat = cat);
                _applyFilter();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: sel
                      ? kAdGold.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: sel ? kAdGold : kAdGold.withOpacity(0.25),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  cat,
                  style: GoogleFonts.cairo(
                    color:
                        sel ? kAdGold : kAdCream.withOpacity(0.55),
                    fontSize: 12,
                    fontWeight:
                        sel ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined,
              color: kAdGold.withOpacity(0.3), size: 56),
          const SizedBox(height: 12),
          Text(
            'Aucun artefact trouvé',
            style: GoogleFonts.cairo(
                color: kAdCream.withOpacity(0.5), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTable() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // Table header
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
                _th('NOM', flex: 4),
                _th('CODE QR', flex: 3),
                _th('IMAGE QR', flex: 2),
                _th('CATÉGORIE', flex: 3),
                _th('ÉTAGE', flex: 2),
                _th('3D', flex: 1),
                _th('ACTIONS', flex: 4),
              ],
            ),
          ),

          // Rows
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
              itemCount: _filtered.length,
              separatorBuilder: (_, __) => Divider(
                color: kAdGold.withOpacity(0.08),
                height: 0.5,
              ),
              itemBuilder: (_, i) =>
                  _buildRow(_filtered[i], i),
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

  Widget _buildRow(Artifact artifact, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // #
          Expanded(
            flex: 1,
            child: Text(
              '${index + 1}',
              style: GoogleFonts.montserrat(
                color: kAdCream.withOpacity(0.4),
                fontSize: 12,
              ),
            ),
          ),
          // Name
          Expanded(
            flex: 4,
            child: Row(
              children: [
                Text(
                  artifact.name,
                  style: GoogleFonts.cairo(
                    color: kAdCream.withOpacity(0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (artifact.has3d) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('3D',
                        style: const TextStyle(
                            color: Colors.lightBlueAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
          ),
          // QR code
          Expanded(
            flex: 3,
            child: Text(
              artifact.qrCode,
              style: GoogleFonts.montserrat(
                color: kAdCream.withOpacity(0.55),
                fontSize: 11,
              ),
            ),
          ),
          // QR image thumbnail
          Expanded(
            flex: 2,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Icon(Icons.qr_code,
                    color: Colors.black87, size: 24),
              ),
            ),
          ),
          // Category
          Expanded(
            flex: 3,
            child: artifact.categoryName != null
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: kAdGold.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      artifact.categoryName!,
                      style: GoogleFonts.cairo(
                        color: kAdGold,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : const SizedBox(),
          ),
          // Floor
          Expanded(
            flex: 2,
            child: Text(
              artifact.floor != null ? '${artifact.floor}' : '—',
              style: GoogleFonts.montserrat(
                color: kAdCream.withOpacity(0.5),
                fontSize: 12,
              ),
            ),
          ),
          // 3D icon
          Expanded(
            flex: 1,
            child: artifact.has3d
                ? Icon(Icons.view_in_ar, color: kAdGold, size: 18)
                : Text('—',
                    style: TextStyle(
                        color: kAdCream.withOpacity(0.3),
                        fontSize: 12)),
          ),
          // Actions
          Expanded(
            flex: 4,
            child: Row(
              children: [
                // Modifier
                GestureDetector(
                  onTap: () => _openEdit(artifact),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: kAdGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: kAdGold.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_outlined,
                            color: kAdGold, size: 14),
                        const SizedBox(width: 4),
                        Text('Modifier',
                            style: GoogleFonts.cairo(
                                color: kAdGold, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Supprimer
                GestureDetector(
                  onTap: () => _delete(artifact),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_outline,
                            color: Colors.redAccent, size: 14),
                        const SizedBox(width: 4),
                        Text('Suppr.',
                            style: GoogleFonts.cairo(
                                color: Colors.redAccent, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
