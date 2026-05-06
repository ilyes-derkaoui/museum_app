import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/artifact.dart';
import '../../services/api_service.dart';
import 'admin_dashboard.dart'; // constants

// ─────────────────────────────────────────────────────────
// ADMIN ADD / EDIT ARTIFACT
// ─────────────────────────────────────────────────────────
class AdminAddArtifactScreen extends StatefulWidget {
  final Artifact? existingArtifact;
  const AdminAddArtifactScreen({Key? key, this.existingArtifact})
      : super(key: key);

  @override
  State<AdminAddArtifactScreen> createState() =>
      _AdminAddArtifactScreenState();
}

class _AdminAddArtifactScreenState extends State<AdminAddArtifactScreen> {
  bool get isEditing => widget.existingArtifact != null;

  // Controllers
  final _nameCtrl = TextEditingController();
  final _qrCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _floorCtrl = TextEditingController();

  // Per-language description controllers
  final Map<String, TextEditingController> _transCtrl = {
    'ar': TextEditingController(),
    'fr': TextEditingController(),
    'en': TextEditingController(),
    'es': TextEditingController(),
    'ru': TextEditingController(),
    'zh': TextEditingController(),
    'it': TextEditingController(),
  };

  String _selectedCategory = 'Antiquités';
  bool _has3d = false;
  bool _loading = false;
  String? _error;
  String? _success;
  String _selectedLangTab = 'fr';

  static const _categories = [
    'Antiquités',
    'Armes historiques',
    'Documents militaires',
    'Figures historiques',
    'Islamic Art',
    'Médailles & distinctions',
  ];

  static const _langLabels = {
    'ar': 'العربية',
    'fr': 'Français',
    'en': 'English',
    'es': 'Español',
    'ru': 'Русский',
    'zh': '中文',
    'it': 'Italiano',
  };

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final a = widget.existingArtifact!;
      _nameCtrl.text = a.name;
      _qrCtrl.text = a.qrCode;
      _descCtrl.text = a.description;
      _floorCtrl.text = a.floor?.toString() ?? '';
      _has3d = a.has3d;
      if (a.categoryName != null) _selectedCategory = a.categoryName!;
      // Pre-fill translations
      a.translations.forEach((k, v) {
        _transCtrl[k]?.text = v;
      });
    } else {
      // Auto-generate QR code suggestion
      _qrCtrl.text = 'artifact-${DateTime.now().millisecondsSinceEpoch % 1000}';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qrCtrl.dispose();
    _descCtrl.dispose();
    _floorCtrl.dispose();
    _transCtrl.values.forEach((c) => c.dispose());
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _qrCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Le nom et le code QR sont obligatoires.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    HapticFeedback.mediumImpact();

    final data = {
      'name': _nameCtrl.text.trim(),
      'qr_code': _qrCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'floor': _floorCtrl.text.isNotEmpty
          ? int.tryParse(_floorCtrl.text) ?? 1
          : 1,
      'has_3d': _has3d,
      'category_name': _selectedCategory,
      'translations': {
        for (final k in _transCtrl.keys)
          if (_transCtrl[k]!.text.isNotEmpty) k: _transCtrl[k]!.text.trim(),
      },
    };

    bool ok;
    if (isEditing) {
      ok = await ApiService.updateArtifact(widget.existingArtifact!.id, data);
    } else {
      ok = await ApiService.createArtifact(data);
    }

    if (mounted) {
      setState(() => _loading = false);
      if (ok) {
        HapticFeedback.heavyImpact();
        setState(() =>
            _success = isEditing ? 'Artefact mis à jour !' : 'Artefact créé !');
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) Navigator.pop(context);
        });
      } else {
        setState(() =>
            _error = 'Erreur lors de la sauvegarde. Vérifiez la connexion au serveur.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAdDark,
      body: Row(
        children: [
          // ── Left: Form ────────────────────────────────
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('INFORMATIONS GÉNÉRALES'),
                        const SizedBox(height: 16),

                        // Name
                        _label('NOM DE L\'ARTEFACT *'),
                        const SizedBox(height: 6),
                        _textField(_nameCtrl, hint: 'Ex: Sabre de l\'Émir Abd el-Kader'),
                        const SizedBox(height: 16),

                        // QR Code
                        _label('CODE QR (identifiant unique) *'),
                        const SizedBox(height: 6),
                        _textField(_qrCtrl,
                            hint: 'artifact-001',
                            prefix: Icons.qr_code_rounded),
                        const SizedBox(height: 16),

                        // Category + Floor row
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('CATÉGORIE'),
                                  const SizedBox(height: 6),
                                  _categoryDropdown(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('ÉTAGE'),
                                  const SizedBox(height: 6),
                                  _textField(_floorCtrl,
                                      hint: '1',
                                      keyboardType: TextInputType.number,
                                      prefix: Icons.layers_outlined),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            // 3D toggle
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('MODÈLE 3D'),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _has3d = !_has3d),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      height: 46,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      decoration: BoxDecoration(
                                        color: _has3d
                                            ? kAdGold.withOpacity(0.15)
                                            : kAdDark2.withOpacity(0.8),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _has3d
                                              ? kAdGold
                                              : kAdGold.withOpacity(0.2),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.view_in_ar,
                                              color: _has3d
                                                  ? kAdGold
                                                  : kAdCream.withOpacity(0.4),
                                              size: 18),
                                          const SizedBox(width: 8),
                                          Text(
                                            _has3d ? 'Oui' : 'Non',
                                            style: GoogleFonts.cairo(
                                              color: _has3d
                                                  ? kAdGold
                                                  : kAdCream.withOpacity(0.5),
                                              fontSize: 13,
                                              fontWeight: _has3d
                                                  ? FontWeight.w700
                                                  : FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Description section with language tabs
                        _sectionTitle('DESCRIPTIONS MULTILINGUES'),
                        const SizedBox(height: 12),
                        _buildLangTabs(),
                        const SizedBox(height: 12),
                        _buildTranslationField(),
                        const SizedBox(height: 32),

                        // Error / Success
                        if (_error != null) _alertBox(_error!, isError: true),
                        if (_success != null)
                          _alertBox(_success!, isError: false),
                        if (_error != null || _success != null)
                          const SizedBox(height: 16),

                        // Save button
                        GestureDetector(
                          onTap: _loading ? null : _save,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: _loading
                                  ? null
                                  : const LinearGradient(colors: [
                                      Color(0xFFC9A84C),
                                      Color(0xFFE8C97A),
                                      Color(0xFFC9A84C),
                                    ]),
                              color: _loading
                                  ? kAdGold.withOpacity(0.4)
                                  : null,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: _loading
                                  ? []
                                  : [
                                      BoxShadow(
                                        color: kAdGold.withOpacity(0.3),
                                        blurRadius: 16,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                            ),
                            child: _loading
                                ? Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          color: kAdDark, strokeWidth: 2.5),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        isEditing
                                            ? Icons.save_rounded
                                            : Icons.add_rounded,
                                        color: kAdDark,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        isEditing
                                            ? 'ENREGISTRER LES MODIFICATIONS'
                                            : 'CRÉER L\'ARTEFACT',
                                        style: GoogleFonts.montserrat(
                                          color: kAdDark,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Right: Preview / Info ─────────────────────
          Container(
            width: 240,
            decoration: BoxDecoration(
              color: kAdDark2,
              border: Border(
                left:
                    BorderSide(color: kAdGold.withOpacity(0.15), width: 0.5),
              ),
            ),
            child: _buildRightPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
      decoration: BoxDecoration(
        color: kAdDark2,
        border: Border(
          bottom:
              BorderSide(color: kAdGold.withOpacity(0.15), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: kAdGold.withOpacity(0.35)),
              ),
              child: Icon(Icons.arrow_back_ios_new,
                  color: kAdGold, size: 16),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            isEditing ? 'Modifier l\'artefact' : 'Nouvel artefact',
            style: GoogleFonts.crimsonText(
              color: kAdCream,
              fontSize: 26,
              fontStyle: FontStyle.italic,
            ),
          ),
          const Spacer(),
          if (isEditing)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: kAdGold.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kAdGold.withOpacity(0.3)),
              ),
              child: Text(
                '#${widget.existingArtifact!.id}',
                style: GoogleFonts.montserrat(
                    color: kAdGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
                color: kAdGold, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(text,
            style: GoogleFonts.montserrat(
              color: kAdGold.withOpacity(0.7),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            )),
      ],
    );
  }

  Widget _label(String text) {
    return Text(text,
        style: GoogleFonts.montserrat(
          color: kAdCream.withOpacity(0.4),
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ));
  }

  Widget _textField(TextEditingController ctrl,
      {String hint = '',
      IconData? prefix,
      TextInputType? keyboardType,
      int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: kAdDark2.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kAdGold.withOpacity(0.2)),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: GoogleFonts.cairo(color: kAdCream, fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(
              color: kAdCream.withOpacity(0.25), fontSize: 13),
          prefixIcon: prefix != null
              ? Icon(prefix, color: kAdGold.withOpacity(0.5), size: 18)
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _categoryDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: kAdDark2.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kAdGold.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCategory,
          isExpanded: true,
          dropdownColor: const Color(0xFF142214),
          iconEnabledColor: kAdGold.withOpacity(0.6),
          style: GoogleFonts.cairo(color: kAdCream, fontSize: 13),
          items: _categories
              .map((cat) => DropdownMenuItem(
                    value: cat,
                    child: Text(cat),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedCategory = v);
          },
        ),
      ),
    );
  }

  Widget _buildLangTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _transCtrl.keys.map((code) {
          final sel = _selectedLangTab == code;
          return GestureDetector(
            onTap: () => setState(() => _selectedLangTab = code),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? kAdGold.withOpacity(0.15) : kAdDark2.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: sel ? kAdGold : kAdGold.withOpacity(0.2),
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  Text(code.toUpperCase(),
                      style: GoogleFonts.montserrat(
                          color: sel ? kAdGold : kAdCream.withOpacity(0.5),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1)),
                  if (_transCtrl[code]!.text.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                          color: Colors.greenAccent,
                          shape: BoxShape.circle),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTranslationField() {
    final ctrl = _transCtrl[_selectedLangTab]!;
    final lang = _langLabels[_selectedLangTab] ?? _selectedLangTab;
    final isRTL = _selectedLangTab == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('DESCRIPTION — $lang'),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: kAdDark2.withOpacity(0.8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kAdGold.withOpacity(0.2)),
          ),
          child: Directionality(
            textDirection:
                isRTL ? TextDirection.rtl : TextDirection.ltr,
            child: TextField(
              controller: ctrl,
              maxLines: 5,
              onChanged: (_) => setState(() {}), // refresh dot indicator
              style: GoogleFonts.cairo(color: kAdCream, fontSize: 13, height: 1.7),
              decoration: InputDecoration(
                hintText: isRTL
                    ? 'أدخل وصف القطعة باللغة العربية...'
                    : 'Saisissez la description de l\'artefact en $lang...',
                hintStyle: GoogleFonts.cairo(
                    color: kAdCream.withOpacity(0.2), fontSize: 12),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _alertBox(String message, {required bool isError}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isError
            ? Colors.red.withOpacity(0.1)
            : Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isError
              ? Colors.red.withOpacity(0.4)
              : Colors.green.withOpacity(0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: isError ? Colors.redAccent : Colors.greenAccent,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: GoogleFonts.cairo(
                    color: isError ? Colors.redAccent : Colors.greenAccent,
                    fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildRightPanel() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            'APERÇU',
            style: GoogleFonts.montserrat(
              color: kAdGold.withOpacity(0.6),
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),

          // Preview card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1B0D),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kAdGold.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image placeholder
                Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF142214),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image_outlined,
                          color: kAdGold.withOpacity(0.3), size: 32),
                      const SizedBox(height: 4),
                      Text('Images à ajouter',
                          style: GoogleFonts.cairo(
                              color: kAdCream.withOpacity(0.25),
                              fontSize: 10)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Category badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: kAdGold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _selectedCategory,
                    style: GoogleFonts.cairo(
                        color: kAdGold, fontSize: 10),
                  ),
                ),
                const SizedBox(height: 8),
                // Name preview
                Text(
                  _nameCtrl.text.isEmpty
                      ? 'Nom de l\'artefact'
                      : _nameCtrl.text,
                  style: GoogleFonts.amiri(
                    color: _nameCtrl.text.isEmpty
                        ? kAdCream.withOpacity(0.25)
                        : kAdGoldLight,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                // QR code
                Row(
                  children: [
                    Icon(Icons.qr_code,
                        color: kAdCream.withOpacity(0.3), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      _qrCtrl.text.isEmpty ? '—' : _qrCtrl.text,
                      style: GoogleFonts.montserrat(
                          color: kAdCream.withOpacity(0.35), fontSize: 11),
                    ),
                  ],
                ),
                if (_has3d) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.view_in_ar,
                          color: Colors.lightBlueAccent.withOpacity(0.7),
                          size: 14),
                      const SizedBox(width: 4),
                      Text('Modèle 3D disponible',
                          style: GoogleFonts.cairo(
                              color: Colors.lightBlueAccent.withOpacity(0.7),
                              fontSize: 10)),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tips
          Text(
            'CONSEILS',
            style: GoogleFonts.montserrat(
              color: kAdGold.withOpacity(0.6),
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          _tip(Icons.qr_code,
              'Le code QR doit être unique et correspondre à l\'étiquette sur la vitrine.'),
          _tip(Icons.translate,
              'Remplissez au moins le français ou l\'arabe pour les descriptions.'),
          _tip(Icons.view_in_ar,
              'Activez "Modèle 3D" uniquement si un fichier 3D est disponible.'),
        ],
      ),
    );
  }

  Widget _tip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kAdGold.withOpacity(0.4), size: 14),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(
                color: kAdCream.withOpacity(0.35),
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
