import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/chat_api.dart';
import 'voice_interaction_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _sessionId;
  List<_UiMessage> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _messages = [
      _UiMessage(
        text: "Hello! I'm Scholarly, your AI study assistant. What would you like to learn today?",
        isUser: false,
        time: _timeStr(DateTime.now()),
      )
    ];
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _timeStr(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $ampm';
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isSending) return;

    _inputController.clear();
    setState(() {
      _messages.add(_UiMessage(text: text, isUser: true, time: _timeStr(DateTime.now())));
      _isSending = true;
    });
    _scrollToBottom();

    try {
      final result = await chatApi.sendMessage(message: text, sessionId: _sessionId);
      final aiText = result['response'] as String? ?? '';
      _sessionId ??= result['session_id'] as String?;
      setState(() {
        _messages.add(_UiMessage(text: aiText, isUser: false, time: _timeStr(DateTime.now())));
      });
    } catch (e) {
      setState(() {
        _messages.add(_UiMessage(
          text: 'Sorry, I could not reach the server. Please check your connection.',
          isUser: false, time: _timeStr(DateTime.now()), isError: true,
        ));
      });
    } finally {
      setState(() => _isSending = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Scholarly AI', style: TextStyle(
              fontFamily: 'Manrope', fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.onSurface,
            )),
            Text('Always ready to help', style: TextStyle(
              fontFamily: 'PlusJakartaSans', fontSize: 11, color: AppColors.onSurfaceVariant,
            )),
          ]),
        ]),
        actions: [
          IconButton(
            icon: Icon(Icons.mic_none_rounded, color: AppColors.onSurface),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const VoiceInteractionScreen())),
          ),
          IconButton(
            icon: Icon(Icons.add_comment_outlined, color: AppColors.onSurface),
            onPressed: () => setState(() { _messages = [
              _UiMessage(text: "Hello! I'm Scholarly, your AI study assistant. What would you like to learn today?",
                  isUser: false, time: _timeStr(DateTime.now()))
            ]; _sessionId = null; }),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _messages.length + (_isSending ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == _messages.length && _isSending) return _TypingIndicator();
              return _MessageBubble(msg: _messages[i]);
            },
          ),
        ),

        // Input bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.outlineVariant.withOpacity(0.2))),
          ),
          child: SafeArea(
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Ask me anything...',
                    hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5),
                        fontFamily: 'PlusJakartaSans', fontSize: 15),
                    filled: true, fillColor: AppColors.surfaceContainer,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: AppColors.primary.withOpacity(0.4), width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _isSending ? null : _sendMessage,
                child: Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: _isSending ? AppColors.surfaceContainerHigh : AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _isSending
                      ? Padding(padding: const EdgeInsets.all(14),
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.onPrimary))
                      : Icon(Icons.send_rounded, color: AppColors.onPrimary, size: 20),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _UiMessage {
  final String text;
  final bool isUser;
  final String time;
  final bool isError;
  const _UiMessage({required this.text, required this.isUser, required this.time, this.isError = false});
}

class _MessageBubble extends StatelessWidget {
  final _UiMessage msg;
  const _MessageBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!msg.isUser) ...[
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 14),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: msg.isError
                    ? AppColors.error.withOpacity(0.08)
                    : msg.isUser ? AppColors.primary : AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(18).copyWith(
                  bottomLeft: msg.isUser ? null : const Radius.circular(4),
                  bottomRight: msg.isUser ? const Radius.circular(4) : null,
                ),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(msg.text, style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 14,
                  color: msg.isError ? AppColors.error
                      : msg.isUser ? AppColors.onPrimary : AppColors.onSurface,
                  height: 1.5,
                )),
                const SizedBox(height: 4),
                Text(msg.time, style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 10,
                  color: msg.isUser ? AppColors.onPrimary.withOpacity(0.6) : AppColors.onSurfaceVariant,
                )),
              ]),
            ),
          ),
          if (msg.isUser) const SizedBox(width: 36),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(8)),
        child: Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 14),
      ),
      const SizedBox(width: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(18).copyWith(
            bottomLeft: const Radius.circular(4),
          ),
        ),
        child: Row(children: [
          _Dot(delay: 0), const SizedBox(width: 4),
          _Dot(delay: 200), const SizedBox(width: 4),
          _Dot(delay: 400),
        ]),
      ),
    ]);
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _anim,
    child: Container(width: 6, height: 6,
        decoration: BoxDecoration(color: AppColors.onSurfaceVariant, shape: BoxShape.circle)),
  );
}
