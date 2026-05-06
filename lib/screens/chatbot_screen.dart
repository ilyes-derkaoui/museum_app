import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/language_service.dart';
import '../services/api_service.dart';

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
// CHAT MESSAGE MODEL
// ─────────────────────────────────────────────────────────
class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;
  bool isLoading;

  _ChatMessage({
    required this.text,
    required this.isUser,
    this.isLoading = false,
  }) : time = DateTime.now();
}

// ─────────────────────────────────────────────────────────
// CHATBOT SCREEN
// ─────────────────────────────────────────────────────────
class ChatbotScreen extends StatefulWidget {
  /// Optional artifact context — gives the bot context about current item
  final String? artifactContext;
  final String? artifactName;

  const ChatbotScreen({
    Key? key,
    this.artifactContext,
    this.artifactName,
  }) : super(key: key);

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen>
    with TickerProviderStateMixin {
  final LanguageService _lang = LanguageService();
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _sending = false;
  late AnimationController _typingCtrl;

  // Suggested quick questions per language
  Map<String, List<String>> get _suggestions => {
        'ar': [
          'ما تاريخ هذه القطعة؟',
          'من صنع هذا السلاح؟',
          'ما أهمية هذه المعركة؟',
          'أخبرني عن الثورة الجزائرية',
        ],
        'fr': [
          'Quelle est l\'histoire de cet artefact ?',
          'Qui a fabriqué cette arme ?',
          'Parlez-moi de la guerre d\'indépendance',
          'Quelle est l\'importance de cette pièce ?',
        ],
        'en': [
          'What is the history of this artifact?',
          'Tell me about the Algerian War of Independence',
          'Who created this weapon?',
          'What battles are linked to this collection?',
        ],
        'es': [
          '¿Cuál es la historia de este artefacto?',
          'Háblame de la guerra de independencia argelina',
          '¿Quién fabricó esta arma?',
        ],
        'ru': [
          'Какова история этого артефакта?',
          'Расскажите об алжирской войне за независимость',
          'Кто создал это оружие?',
        ],
        'zh': [
          '这件文物的历史是什么？',
          '告诉我阿尔及利亚独立战争',
          '谁制造了这件武器？',
        ],
        'it': [
          'Qual è la storia di questo artefatto?',
          'Parlami della guerra d\'indipendenza algerina',
        ],
      };

  List<String> get _currentSuggestions =>
      _suggestions[_lang.currentLang] ?? _suggestions['fr']!;

  @override
  void initState() {
    super.initState();
    _lang.addListener(_rebuild);
    _typingCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    // Initial greeting from bot
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _addBotMessage(_greeting);
    });
  }

  String get _greeting {
    final name = widget.artifactName;
    switch (_lang.currentLang) {
      case 'ar':
        return name != null
            ? 'مرحباً! أنا مساعدك التاريخي. يمكنني إخبارك عن "$name" وتاريخ المتحف المركزي للجيش الوطني الشعبي. كيف يمكنني مساعدتك؟'
            : 'مرحباً! أنا مساعدك التاريخي في المتحف المركزي للجيش. يمكنني الإجابة على أسئلتك حول المجموعات والتاريخ العسكري الجزائري.';
      case 'en':
        return name != null
            ? 'Hello! I\'m your historical assistant. I can tell you about "$name" and the Central Army Museum\'s collections. How can I help?'
            : 'Hello! I\'m your historical guide at the Central Army Museum. Ask me anything about the collections and Algerian military history.';
      case 'es':
        return name != null
            ? '¡Hola! Soy tu asistente histórico. Puedo contarte sobre "$name" y las colecciones del museo. ¿En qué puedo ayudarte?'
            : '¡Hola! Soy tu guía histórico en el Museo Central del Ejército. Pregúntame sobre las colecciones y la historia militar argelina.';
      case 'ru':
        return name != null
            ? 'Здравствуйте! Я ваш исторический ассистент. Я могу рассказать вам о "$name" и коллекциях музея.'
            : 'Здравствуйте! Я ваш исторический гид в Центральном военном музее. Задайте мне вопросы о коллекциях.';
      case 'zh':
        return name != null
            ? '您好！我是您的历史助手。我可以告诉您关于"$name"和博物馆藏品的信息。'
            : '您好！我是中央军事博物馆的历史向导。请问我关于藏品和阿尔及利亚军事历史的问题。';
      default: // fr + it
        return name != null
            ? 'Bonjour ! Je suis votre assistant historique. Je peux vous parler de « $name » et des collections du Musée Central de l\'Armée. Comment puis-je vous aider ?'
            : 'Bonjour ! Je suis votre guide historique au Musée Central de l\'Armée Nationale Populaire. Posez-moi vos questions sur les collections et l\'histoire militaire algérienne.';
    }
  }

  void _rebuild() => setState(() {});

  void _addBotMessage(String text) {
    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: false));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? overrideText]) async {
    final text = overrideText ?? _inputCtrl.text.trim();
    if (text.isEmpty || _sending) return;

    HapticFeedback.lightImpact();
    _inputCtrl.clear();

    // Add user message
    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _sending = true;
    });
    _scrollToBottom();

    // Add loading placeholder
    final loadingMsg =
        _ChatMessage(text: '...', isUser: false, isLoading: true);
    setState(() => _messages.add(loadingMsg));
    _scrollToBottom();

    // Build context-aware prompt
    String contextNote = '';
    if (widget.artifactContext != null) {
      contextNote =
          '\n\n[CONTEXTE: Le visiteur consulte actuellement: ${widget.artifactName ?? "un artefact"}. Description: ${widget.artifactContext}]';
    }

    // Call the API
    final response = await ApiService.askChatbot(
      question: text,
      language: _lang.currentLang,
      artifactContext: contextNote,
    );

    if (mounted) {
      setState(() {
        _messages.remove(loadingMsg);
        _sending = false;
        _messages.add(_ChatMessage(text: response, isUser: false));
      });
      _scrollToBottom();
    }
  }

  @override
  void dispose() {
    _lang.removeListener(_rebuild);
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    _typingCtrl.dispose();
    super.dispose();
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
            // ── Subtle background gradient ─────────────
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0A130A),
                      Color(0xFF0D1B0D),
                      Color(0xFF142214),
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  // ── Header ───────────────────────────
                  _buildHeader(isRTL),

                  // ── Messages ─────────────────────────
                  Expanded(
                    child: _messages.isEmpty
                        ? _buildWelcomeState()
                        : ListView.builder(
                            controller: _scrollCtrl,
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                            physics: const BouncingScrollPhysics(),
                            itemCount: _messages.length,
                            itemBuilder: (_, i) =>
                                _buildMessageBubble(_messages[i], isRTL),
                          ),
                  ),

                  // ── Quick suggestions ─────────────────
                  if (_messages.length <= 1) _buildSuggestions(isRTL),

                  // ── Input bar ────────────────────────
                  _buildInputBar(isRTL),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── HEADER ──────────────────────────────────────────────
  Widget _buildHeader(bool isRTL) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _kDark.withOpacity(0.9),
        border: Border(
          bottom: BorderSide(color: _kGold.withOpacity(0.2), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Back
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _kGold.withOpacity(0.35)),
              ),
              child: Icon(
                isRTL ? Icons.arrow_forward_ios : Icons.arrow_back_ios_new,
                color: _kGold,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Bot avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFC9A84C), Color(0xFFE8C97A)],
              ),
            ),
            child: Icon(Icons.history_edu_rounded, color: _kDark, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(
                  _lang.currentLang == 'ar'
                      ? 'المرشد التاريخي'
                      : _lang.currentLang == 'en'
                          ? 'Historical Guide'
                          : _lang.currentLang == 'es'
                              ? 'Guía Histórico'
                              : _lang.currentLang == 'ru'
                                  ? 'Исторический гид'
                                  : _lang.currentLang == 'zh'
                                      ? '历史向导'
                                      : 'Guide Historique',
                  style: GoogleFonts.cairo(
                    color: _kGoldLight,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (widget.artifactName != null)
                  Text(
                    widget.artifactName!,
                    style: GoogleFonts.cairo(
                      color: _kCream.withOpacity(0.45),
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.greenAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _lang.currentLang == 'ar'
                            ? 'متصل'
                            : _lang.currentLang == 'en'
                                ? 'Online'
                                : 'En ligne',
                        style: GoogleFonts.cairo(
                          color: _kCream.withOpacity(0.45),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          // Language chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _kGold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kGold.withOpacity(0.3)),
            ),
            child: Text(
              _lang.currentLang.toUpperCase(),
              style: GoogleFonts.montserrat(
                color: _kGold,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── WELCOME STATE ───────────────────────────────────────
  Widget _buildWelcomeState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFC9A84C), Color(0xFFE8C97A)],
              ),
              boxShadow: [
                BoxShadow(
                  color: _kGold.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(Icons.history_edu_rounded, color: _kDark, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            _lang.currentLang == 'ar'
                ? 'المرشد التاريخي'
                : _lang.currentLang == 'en'
                    ? 'Historical Guide'
                    : 'Guide Historique',
            style: GoogleFonts.amiri(
              color: _kGoldLight,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _lang.currentLang == 'ar'
                ? 'مساعدك الذكي لاستكشاف التاريخ العسكري'
                : _lang.currentLang == 'en'
                    ? 'Your AI assistant for military history'
                    : 'Votre assistant IA pour l\'histoire militaire',
            style: GoogleFonts.cairo(
              color: _kCream.withOpacity(0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ── MESSAGE BUBBLE ──────────────────────────────────────
  Widget _buildMessageBubble(_ChatMessage msg, bool isRTL) {
    final isUser = msg.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Bot avatar
          if (!isUser) ...[
            Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(right: 8, bottom: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFC9A84C), Color(0xFFE8C97A)],
                ),
              ),
              child:
                  Icon(Icons.history_edu_rounded, color: _kDark, size: 15),
            ),
          ],

          // Bubble
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? _kGold.withOpacity(0.15)
                    : _kDark2.withOpacity(0.9),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: Border.all(
                  color: isUser
                      ? _kGold.withOpacity(0.3)
                      : _kGold.withOpacity(0.1),
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: msg.isLoading
                  ? _buildTypingIndicator()
                  : Text(
                      msg.text,
                      style: GoogleFonts.cairo(
                        color: isUser ? _kGoldLight : _kCream.withOpacity(0.9),
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
            ),
          ),

          // User icon
          if (isUser) ...[
            Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(left: 8, bottom: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kGold.withOpacity(0.2),
                border: Border.all(color: _kGold.withOpacity(0.4)),
              ),
              child: Icon(Icons.person_outline, color: _kGold, size: 15),
            ),
          ],
        ],
      ),
    );
  }

  // ── TYPING INDICATOR ────────────────────────────────────
  Widget _buildTypingIndicator() {
    return AnimatedBuilder(
      animation: _typingCtrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i * 0.3;
            final opacity = (((_typingCtrl.value + delay) % 1.0));
            return Container(
              width: 7,
              height: 7,
              margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
              decoration: BoxDecoration(
                color: _kGold.withOpacity(0.4 + opacity * 0.6),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }

  // ── SUGGESTIONS ─────────────────────────────────────────
  Widget _buildSuggestions(bool isRTL) {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const BouncingScrollPhysics(),
        itemCount: _currentSuggestions.length,
        itemBuilder: (_, i) {
          return GestureDetector(
            onTap: () => _send(_currentSuggestions[i]),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _kDark2.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _kGold.withOpacity(0.3)),
              ),
              child: Text(
                _currentSuggestions[i],
                style: GoogleFonts.cairo(
                  color: _kCream.withOpacity(0.75),
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── INPUT BAR ───────────────────────────────────────────
  Widget _buildInputBar(bool isRTL) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      decoration: BoxDecoration(
        color: _kDark.withOpacity(0.95),
        border: Border(
          top: BorderSide(color: _kGold.withOpacity(0.15), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Text input
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _kDark2.withOpacity(0.8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _kGold.withOpacity(0.2)),
              ),
              child: TextField(
                controller: _inputCtrl,
                maxLines: null,
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                style: GoogleFonts.cairo(color: _kCream, fontSize: 14),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: _lang.currentLang == 'ar'
                      ? 'اسأل عن المقتنيات أو التاريخ...'
                      : _lang.currentLang == 'en'
                          ? 'Ask about the collections or history...'
                          : _lang.currentLang == 'es'
                              ? 'Pregunta sobre las colecciones...'
                              : _lang.currentLang == 'ru'
                                  ? 'Спросите о коллекциях...'
                                  : _lang.currentLang == 'zh'
                                      ? '询问藏品或历史...'
                                      : 'Posez une question sur les collections...',
                  hintStyle: GoogleFonts.cairo(
                      color: _kCream.withOpacity(0.3), fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Send button
          GestureDetector(
            onTap: _send,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: _sending
                    ? null
                    : const LinearGradient(
                        colors: [Color(0xFFC9A84C), Color(0xFFE8C97A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                color: _sending ? _kGold.withOpacity(0.3) : null,
                shape: BoxShape.circle,
                boxShadow: _sending
                    ? []
                    : [
                        BoxShadow(
                          color: _kGold.withOpacity(0.4),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
              ),
              child: _sending
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                          color: _kDark, strokeWidth: 2),
                    )
                  : Icon(
                      isRTL ? Icons.send : Icons.send,
                      color: _kDark,
                      size: 20,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// FLOATING CHAT BUTTON — reusable widget
// ─────────────────────────────────────────────────────────
class ChatbotFab extends StatelessWidget {
  final String? artifactContext;
  final String? artifactName;

  const ChatbotFab({Key? key, this.artifactContext, this.artifactName})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => ChatbotScreen(
              artifactContext: artifactContext,
              artifactName: artifactName,
            ),
            transitionsBuilder: (_, anim, __, child) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
          ),
        );
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFC9A84C), Color(0xFFE8C97A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC9A84C).withOpacity(0.45),
              blurRadius: 16,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(Icons.history_edu_rounded,
            color: const Color(0xFF0D1B0D), size: 26),
      ),
    );
  }
}
