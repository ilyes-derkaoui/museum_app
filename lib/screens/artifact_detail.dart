import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/artifact.dart';
import '../services/language_service.dart';
import '../services/api_service.dart';
import 'chatbot_screen.dart';

// ─────────────────────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────────────────────
const Color _kGold = Color(0xFFC9A84C);
const Color _kGoldLight = Color(0xFFE8C97A);
const Color _kDark = Color(0xFF0D1B0D);
const Color _kDark2 = Color(0xFF142214);
const Color _kDark3 = Color(0xFF1A2E1A);
const Color _kCream = Color(0xFFF5F0E8);

// ─────────────────────────────────────────────────────────
// ARTIFACT DETAIL SCREEN
// ─────────────────────────────────────────────────────────
class ArtifactDetailScreen extends StatefulWidget {
  final Artifact artifact;
  final List<Artifact> allArtifacts; // for related artifacts

  const ArtifactDetailScreen({
    Key? key,
    required this.artifact,
    this.allArtifacts = const [],
  }) : super(key: key);

  @override
  State<ArtifactDetailScreen> createState() => _ArtifactDetailScreenState();
}

class _ArtifactDetailScreenState extends State<ArtifactDetailScreen>
    with TickerProviderStateMixin {
  final LanguageService _lang = LanguageService();
  late PageController _pageCtrl;
  int _currentPage = 0;
  bool _isPlaying = false; // audio narration toggle
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  bool _showLangPanel = false;

  // Scan count (loaded from artifact, updated locally)
  late int _scanCount;

  // Rating
  int _userRating = 0;
  bool _ratingSubmitted = false;

  @override
  void initState() {
    super.initState();
    _lang.addListener(_rebuild);
    _pageCtrl = PageController();
    _scanCount = widget.artifact.scanCount;

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();

    // Record this scan
    ApiService.postScan(widget.artifact.id, _lang.currentLang);
    setState(() => _scanCount++);
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_rebuild);
    _pageCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // Related artifacts: same category, different id
  List<Artifact> get _relatedArtifacts => widget.allArtifacts
      .where((a) =>
          a.id != widget.artifact.id &&
          a.categoryId == widget.artifact.categoryId)
      .take(5)
      .toList();

  String get _description =>
      widget.artifact.translatedDescription(_lang.currentLang);

  String get _currentShort {
    return LanguageService.languages
        .firstWhere((l) => l['code'] == _lang.currentLang,
            orElse: () => LanguageService.languages[0])['short']!;
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = _lang.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _kDark,
        body: Stack(
          children: [
            // ── Background ──────────────────────────────────
            _buildBackground(),

            // ── Main scrollable content ──────────────────────
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    // Language + back bar
                    _buildTopBar(isRTL),
                    // Scrollable body
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title section
                            _buildTitleSection(isRTL),
                            const SizedBox(height: 4),
                            // Image slider
                            _buildImageSlider(),
                            const SizedBox(height: 20),
                            // Description
                            _buildDescriptionSection(isRTL),
                            const SizedBox(height: 20),
                            // Related artifacts
                            if (_relatedArtifacts.isNotEmpty)
                              _buildRelatedSection(isRTL),
                            const SizedBox(height: 20),
                            // Visitor rating
                            _buildRatingSection(isRTL),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Language panel overlay ─────────────────────
            if (_showLangPanel) _buildLangPanel(),
            if (_showLangPanel)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _showLangPanel = false),
                  behavior: HitTestBehavior.opaque,
                  child: const ColoredBox(color: Colors.transparent),
                ),
              ),

            // ── Chatbot FAB ────────────────────────────────
            // Opens chatbot with artifact context pre-loaded
            Positioned(
              bottom: 24,
              right: 20,
              child: ChatbotFab(
                artifactName: widget.artifact.name,
                artifactContext: _description,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── BACKGROUND ──────────────────────────────────────────
  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A130A), Color(0xFF142214), Color(0xFF0D1B0D)],
          ),
        ),
      ),
    );
  }

  // ── TOP BAR ─────────────────────────────────────────────
  Widget _buildTopBar(bool isRTL) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _kDark.withOpacity(0.9),
        border: Border(
          bottom: BorderSide(color: _kGold.withOpacity(0.25), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // ← Back button
          _IconBtn(
            icon: isRTL ? Icons.arrow_forward_ios : Icons.arrow_back_ios_new,
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
          const SizedBox(width: 8),
          // Language dropdown button
          Expanded(
            child: Center(
              child: _buildLangButton(),
            ),
          ),
          const SizedBox(width: 8),
          // 🔊 Audio narration button
          _AudioBtn(
            isPlaying: _isPlaying,
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _isPlaying = !_isPlaying);
              // TODO: integrate TTS with selected language
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLangButton() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _showLangPanel = !_showLangPanel);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: _showLangPanel
              ? _kGold.withOpacity(0.2)
              : _kDark2.withOpacity(0.6),
          border: Border.all(
            color: _showLangPanel ? _kGold : _kGold.withOpacity(0.5),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language, color: _kGold, size: 14),
            const SizedBox(width: 6),
            Text(
              _currentShort,
              style: GoogleFonts.montserrat(
                color: _kGold,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 4),
            AnimatedRotation(
              turns: _showLangPanel ? 0.5 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(Icons.keyboard_arrow_down, color: _kGold, size: 14),
            ),
          ],
        ),
      ),
    );
  }

  // ── TITLE SECTION ─────────────────────────────────────
  Widget _buildTitleSection(bool isRTL) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kDark2.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kGold.withOpacity(0.2), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment:
            isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Category + eye icon row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Category label
              if (widget.artifact.categoryName != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _kGold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _kGold.withOpacity(0.4)),
                  ),
                  child: Text(
                    widget.artifact.categoryName!,
                    style: GoogleFonts.cairo(
                      color: _kGold,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              // 👁 Scan counter
              Row(
                children: [
                  Icon(Icons.remove_red_eye_outlined,
                      color: _kGold.withOpacity(0.7), size: 16),
                  const SizedBox(width: 5),
                  Text(
                    '$_scanCount',
                    style: GoogleFonts.montserrat(
                      color: _kGold.withOpacity(0.8),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Artifact name
          Text(
            widget.artifact.name,
            style: GoogleFonts.amiri(
              color: _kGoldLight,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          if (widget.artifact.floor != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.layers_outlined,
                    color: _kCream.withOpacity(0.5), size: 14),
                const SizedBox(width: 4),
                Text(
                  'Étage ${widget.artifact.floor}',
                  style: GoogleFonts.cairo(
                    color: _kCream.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
          // Gold divider
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              height: 0.5,
              color: _kGold.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  // ── IMAGE SLIDER ──────────────────────────────────────
  Widget _buildImageSlider() {
    final images = widget.artifact.images;

    return Column(
      children: [
        // Main slider
        Container(
          height: 260,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kGold.withOpacity(0.2)),
            color: _kDark2,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: images.isEmpty
                ? _buildNoImagePlaceholder()
                : PageView.builder(
                    controller: _pageCtrl,
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (_, i) {
                      return _buildSliderImage(images[i]);
                    },
                  ),
          ),
        ),

        // Dot indicators
        if (images.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (i) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentPage == i ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _currentPage == i ? _kGold : _kGold.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildSliderImage(String imageUrl) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildNoImagePlaceholder(),
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                color: _kGold,
                value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded /
                        progress.expectedTotalBytes!
                    : null,
              ),
            );
          },
        ),
        // Gradient overlay at bottom
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  _kDark.withOpacity(0.5),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoImagePlaceholder() {
    return Container(
      color: _kDark2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported_outlined,
              color: _kGold.withOpacity(0.4), size: 48),
          const SizedBox(height: 8),
          Text(
            widget.artifact.has3d ? 'MODÉLISATION 3D' : 'Aucune image',
            style: GoogleFonts.montserrat(
              color: _kGold.withOpacity(0.5),
              fontSize: 12,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  // ── DESCRIPTION ────────────────────────────────────────
  Widget _buildDescriptionSection(bool isRTL) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kDark2.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kGold.withOpacity(0.15), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment:
            isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Section label
          Row(
            children: [
              Container(
                width: 3,
                height: 18,
                decoration: BoxDecoration(
                  color: _kGold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _lang.currentLang == 'ar'
                    ? 'الوصف'
                    : _lang.currentLang == 'fr'
                        ? 'Description'
                        : _lang.currentLang == 'es'
                            ? 'Descripción'
                            : _lang.currentLang == 'ru'
                                ? 'Описание'
                                : _lang.currentLang == 'zh'
                                    ? '描述'
                                    : 'Description',
                style: GoogleFonts.cairo(
                  color: _kGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _description.isNotEmpty
                ? _description
                : 'Cette pièce fait partie de la collection historique du Musée Central de l\'Armée Nationale Populaire.',
            textAlign: isRTL ? TextAlign.right : TextAlign.left,
            style: GoogleFonts.cairo(
              color: _kCream.withOpacity(0.85),
              fontSize: 14,
              height: 1.8,
              fontStyle:
                  _description.isEmpty ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ],
      ),
    );
  }

  // ── RELATED ARTIFACTS ──────────────────────────────────
  Widget _buildRelatedSection(bool isRTL) {
    return Column(
      crossAxisAlignment:
          isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(width: 3, height: 18,
                decoration: BoxDecoration(color: _kGold, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Text(
                _lang.currentLang == 'ar'
                    ? 'قطع ذات صلة'
                    : _lang.currentLang == 'fr'
                        ? 'Artefacts liés'
                        : 'Related artifacts',
                style: GoogleFonts.cairo(
                  color: _kGold,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: _relatedArtifacts.length,
            itemBuilder: (_, i) {
              final rel = _relatedArtifacts[i];
              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => ArtifactDetailScreen(
                        artifact: rel,
                        allArtifacts: widget.allArtifacts,
                      ),
                      transitionsBuilder: (_, anim, __, child) =>
                          FadeTransition(opacity: anim, child: child),
                    ),
                  );
                },
                child: Container(
                  width: 110,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: _kDark2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _kGold.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      // Thumbnail
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(10)),
                        child: SizedBox(
                          height: 75,
                          width: double.infinity,
                          child: rel.images.isNotEmpty
                              ? Image.network(rel.images.first,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _relatedPlaceholder())
                              : _relatedPlaceholder(),
                        ),
                      ),
                      // Name
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            rel.name,
                            style: GoogleFonts.cairo(
                              color: _kCream.withOpacity(0.85),
                              fontSize: 10,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _relatedPlaceholder() => Container(
        color: _kDark3,
        child: Icon(Icons.museum_outlined,
            color: _kGold.withOpacity(0.3), size: 28),
      );

  // ── VISITOR RATING ─────────────────────────────────────
  Widget _buildRatingSection(bool isRTL) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kDark2.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kGold.withOpacity(0.15), width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            _lang.currentLang == 'ar'
                ? 'قيّم هذه القطعة'
                : _lang.currentLang == 'fr'
                    ? 'Évaluez cette pièce'
                    : 'Rate this artifact',
            style: GoogleFonts.cairo(
              color: _kCream.withOpacity(0.8),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (!_ratingSubmitted)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _userRating = i + 1);
                    Future.delayed(const Duration(milliseconds: 400), () {
                      ApiService.postFeedback(
                          widget.artifact.id, i + 1, '');
                      setState(() => _ratingSubmitted = true);
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      i < _userRating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: _kGold,
                      size: 32,
                    ),
                  ),
                );
              }),
            )
          else
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      i < _userRating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: _kGold,
                      size: 24,
                    ),
                  )),
                ),
                const SizedBox(height: 8),
                Text(
                  _lang.currentLang == 'ar' ? 'شكراً لتقييمك!' :
                  _lang.currentLang == 'fr' ? 'Merci pour votre avis !' :
                  'Thank you for your rating!',
                  style: GoogleFonts.cairo(
                    color: _kGold.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ── LANG PANEL ─────────────────────────────────────────
  Widget _buildLangPanel() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 60,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF101F10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kGold.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.6),
                  blurRadius: 20,
                  spreadRadius: 2)
            ],
          ),
          child: Column(
            children: LanguageService.languages.map((lang) {
              final sel = lang['code'] == _lang.currentLang;
              return InkWell(
                onTap: () {
                  _lang.setLanguage(lang['code']!);
                  setState(() => _showLangPanel = false);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color:
                        sel ? _kGold.withOpacity(0.15) : Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      Text(lang['flag']!, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          lang['label']!,
                          style: GoogleFonts.cairo(
                            color: sel ? _kGold : _kCream.withOpacity(0.85),
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                      Text(
                        lang['short']!,
                        style: TextStyle(
                            color: _kGold.withOpacity(0.6),
                            fontSize: 11,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// SMALL ICON BUTTON
// ─────────────────────────────────────────────────────────
class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.black26,
          shape: BoxShape.circle,
          border: Border.all(color: _kGold.withOpacity(0.4)),
        ),
        child: Icon(icon, color: _kGold, size: 17),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// AUDIO NARRATION BUTTON
// ─────────────────────────────────────────────────────────
class _AudioBtn extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onTap;

  const _AudioBtn({required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isPlaying ? _kGold.withOpacity(0.2) : Colors.black26,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isPlaying ? _kGold : _kGold.withOpacity(0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlaying ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: _kGold,
              size: 16,
            ),
            const SizedBox(width: 5),
            Text(
              'NARRATION',
              style: GoogleFonts.montserrat(
                color: _kGold,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
