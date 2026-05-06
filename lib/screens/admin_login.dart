import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'admin/admin_dashboard.dart';
import 'package:flutter/material.dart';
// ─────────────────────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────────────────────
const Color _kGold = Color(0xFFC9A84C);
const Color _kGoldLight = Color(0xFFE8C97A);
const Color _kDark = Color(0xFF0D1B0D);
const Color _kDark2 = Color(0xFF142214);
const Color _kCream = Color(0xFFF5F0E8);

// ─────────────────────────────────────────────────────────
// ADMIN LOGIN SCREEN
// ─────────────────────────────────────────────────────────
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({Key? key}) : super(key: key);

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _rememberMe = false;
  bool _loading = false;
  String? _error;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Veuillez remplir tous les champs.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    HapticFeedback.mediumImpact();

    final result = await ApiService.adminLogin(
      _emailCtrl.text.trim(),
      _passCtrl.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result['success'] == true) {
      HapticFeedback.heavyImpact();
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const AdminDashboard(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } else {
      HapticFeedback.vibrate();
      setState(() => _error = result['message'] ?? 'Erreur d\'authentification.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _kDark,
      body: Stack(
        children: [
          // ── Background gradient ────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.6, -0.3),
                  radius: 1.2,
                  colors: [Color(0xFF1A3520), Color(0xFF0A130A)],
                ),
              ),
            ),
          ),

          // ── Gold corner accent top-right ──────────────
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: _kGold.withOpacity(0.08), width: 40),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: _kGold.withOpacity(0.05), width: 50),
              ),
            ),
          ),

          // ── Main content ──────────────────────────────
          SafeArea(
            child: Row(
              children: [
                // Left panel (hidden on very small screens)
                if (size.width > 500)
                  Expanded(
                    flex: 4,
                    child: _buildLeftPanel(),
                  ),
                // Right panel — login form
                Expanded(
                  flex: 5,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: _buildLoginForm(),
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

  // ── LEFT PANEL ────────────────────────────────────────
  Widget _buildLeftPanel() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo row
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  border: Border.all(color: _kGold, width: 1.5),
                  shape: BoxShape.circle,
                ),
                child:
                    Icon(Icons.shield_outlined, color: _kGold, size: 26),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MUSÉE MILITAIRE',
                      style: GoogleFonts.montserrat(
                        color: _kGold,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      )),
                  Text('NATIONAL',
                      style: GoogleFonts.montserrat(
                        color: _kGold,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      )),
                  Text('ADMINISTRATION SYSTÈME',
                      style: TextStyle(
                        color: _kCream.withOpacity(0.45),
                        fontSize: 8,
                        letterSpacing: 1.5,
                      )),
                ],
              ),
            ],
          ),

          const Spacer(),

          // Arabic title
          Text(
            'المتحف المركزي للجيش',
            textDirection: TextDirection.rtl,
            style: GoogleFonts.amiri(
              color: _kGold.withOpacity(0.9),
              fontSize: 28,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Gardien de la mémoire nationale —\nun patrimoine d\'honneur et de courage.',
            style: GoogleFonts.crimsonText(
              color: _kCream.withOpacity(0.55),
              fontSize: 15,
              fontStyle: FontStyle.italic,
              height: 1.8,
            ),
          ),

          const Spacer(),

          Text(
            '© 2026 · ANP — DIC',
            style: TextStyle(
              color: _kCream.withOpacity(0.25),
              fontSize: 11,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── LOGIN FORM ────────────────────────────────────────
  Widget _buildLoginForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // "ESPACE SÉCURISÉ" label
          Text(
            'ESPACE SÉCURISÉ',
            style: GoogleFonts.montserrat(
              color: _kGold.withOpacity(0.7),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 10),

          // "Bonjour"
          Text(
            'Bonjour',
            style: GoogleFonts.crimsonText(
              color: _kCream,
              fontSize: 38,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Connectez-vous pour accéder au panneau d\'administration.',
            style: GoogleFonts.cairo(
              color: _kCream.withOpacity(0.55),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),

          // Email field
          _FieldLabel(label: 'ADRESSE ÉLECTRONIQUE'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _emailCtrl,
            hint: 'admin@musee.dz',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),

          // Password field
          _FieldLabel(label: 'MOT DE PASSE'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _passCtrl,
            hint: '••••••••',
            icon: Icons.lock_outline,
            obscure: _obscurePass,
            suffix: GestureDetector(
              onTap: () => setState(() => _obscurePass = !_obscurePass),
              child: Icon(
                _obscurePass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: _kGold.withOpacity(0.6),
                size: 20,
              ),
            ),
            onSubmit: (_) => _login(),
          ),
          const SizedBox(height: 16),

          // Remember me
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: _rememberMe
                        ? _kGold.withOpacity(0.2)
                        : Colors.transparent,
                    border: Border.all(
                        color: _rememberMe ? _kGold : _kGold.withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: _rememberMe
                      ? Icon(Icons.check, color: _kGold, size: 13)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Se souvenir de moi',
                style: GoogleFonts.cairo(
                  color: _kCream.withOpacity(0.6),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Error message
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: GoogleFonts.cairo(
                        color: Colors.redAccent,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Login button
          GestureDetector(
            onTap: _loading ? null : _login,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: _loading
                    ? null
                    : const LinearGradient(
                        colors: [Color(0xFFC9A84C), Color(0xFFE8C97A),
                            Color(0xFFC9A84C)],
                      ),
                color: _loading ? _kGold.withOpacity(0.4) : null,
                borderRadius: BorderRadius.circular(6),
                boxShadow: _loading
                    ? []
                    : [
                        BoxShadow(
                          color: _kGold.withOpacity(0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: _loading
                  ? Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: _kDark,
                          strokeWidth: 2.5,
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.login, color: _kDark, size: 18),
                        const SizedBox(width: 10),
                        Text(
                          'ACCÉDER AU TABLEAU DE BORD',
                          style: GoogleFonts.montserrat(
                            color: _kDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 24),

          // Back to public site
          Center(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text(
                '← Retour au site public',
                style: GoogleFonts.cairo(
                  color: _kGold.withOpacity(0.6),
                  fontSize: 13,
                  decoration: TextDecoration.underline,
                  decorationColor: _kGold.withOpacity(0.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
    void Function(String)? onSubmit,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _kDark2.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _kGold.withOpacity(0.25)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        onSubmitted: onSubmit,
        style: GoogleFonts.cairo(
          color: _kCream,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(
            color: _kCream.withOpacity(0.3),
            fontSize: 14,
          ),
          prefixIcon: Icon(icon, color: _kGold.withOpacity(0.6), size: 20),
          suffixIcon: suffix != null
              ? Padding(
                  padding: const EdgeInsets.all(12),
                  child: suffix,
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// FIELD LABEL WIDGET
// ─────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.montserrat(
        color: _kGold.withOpacity(0.7),
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    );
  }
}
