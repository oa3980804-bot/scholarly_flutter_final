import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/chat_api.dart';

/// Voice Interaction Screen
/// 
/// NOTE: Real microphone recording requires the `record` package 
/// (pub.dev/packages/record). Since it needs native setup, this screen
/// currently shows a typed-input fallback that sends to the same
/// /chat/send endpoint. To enable actual mic: add `record: ^5.0.0`
/// to pubspec.yaml and call `record.start()` / `record.stop()`.

class VoiceInteractionScreen extends StatefulWidget {
  const VoiceInteractionScreen({super.key});

  @override
  State<VoiceInteractionScreen> createState() => _VoiceInteractionScreenState();
}

class _VoiceInteractionScreenState extends State<VoiceInteractionScreen>
    with TickerProviderStateMixin {
  bool _isListening = false;
  bool _isProcessing = false;
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnim;

  String? _transcription;
  String? _aiResponse;
  String? _sessionId;
  String? _error;

  // Quick-access prompts
  final List<String> _quickPrompts = [
    'Summarize my notes',
    'Quiz me on calculus',
    'Start a study session',
    "What's my streak?",
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200),
    );
    _waveController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  // ── Simulates press-to-talk; sends a quick prompt to the AI ──────────

  void _onMicTap() async {
    if (_isProcessing) return;

    if (!_isListening) {
      setState(() { _isListening = true; _transcription = null; _aiResponse = null; _error = null; });
      _pulseController.repeat(reverse: true);
      _waveController.repeat();

      // Simulate 2s "recording" then auto-send a placeholder
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      _pulseController.stop();
      _waveController.stop();
      setState(() { _isListening = false; });
      // Send a mock transcription to show the full flow
      _sendMessage('Can you give me a quick study tip?');
    } else {
      _pulseController.stop();
      _waveController.stop();
      setState(() { _isListening = false; });
    }
  }

  Future<void> _sendMessage(String text) async {
    setState(() { _isProcessing = true; _transcription = text; _aiResponse = null; _error = null; });
    try {
      final result = await chatApi.sendMessage(message: text, sessionId: _sessionId);
      _sessionId ??= result['session_id'] as String?;
      setState(() { _aiResponse = result['response'] as String? ?? ''; _isProcessing = false; });
    } on ApiException catch (e) {
      setState(() { _error = e.message; _isProcessing = false; });
    } catch (_) {
      setState(() { _error = 'Connection error. Is the server running?'; _isProcessing = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.close_rounded, color: AppColors.onSurface, size: 20),
            ),
          ),
        ),
        title: Text('Voice Assistant', style: TextStyle(
          fontFamily: 'Manrope', fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.onSurface,
        )),
        centerTitle: true,
      ),
      body: Column(children: [
        const Spacer(flex: 1),

        // Status text
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            _isProcessing ? 'Thinking...' : _isListening ? 'Listening...' : 'Tap to speak',
            key: ValueKey('$_isListening-$_isProcessing'),
            style: TextStyle(
              fontFamily: 'PlusJakartaSans', fontSize: 18, fontWeight: FontWeight.w600,
              color: (_isListening || _isProcessing) ? AppColors.primary : AppColors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isListening ? 'Release to send' :
          _isProcessing ? 'Getting AI response...' : 'Ask anything about your studies',
          style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13,
              color: AppColors.onSurfaceVariant.withOpacity(0.7)),
        ),

        const Spacer(flex: 1),

        // Transcription card
        if (_transcription != null || _aiResponse != null || _error != null) ...[
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (_transcription != null) ...[
                Row(children: [
                  Icon(Icons.person_outline_rounded, size: 14, color: AppColors.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text('You said:', style: TextStyle(
                    fontFamily: 'PlusJakartaSans', fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant, letterSpacing: 0.5,
                  )),
                ]),
                const SizedBox(height: 6),
                Text(_transcription!, style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 14, fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                )),
              ],
              if (_isProcessing) ...[
                const SizedBox(height: 12),
                Row(children: [
                  SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                  const SizedBox(width: 10),
                  Text('Scholarly is thinking...', style: TextStyle(
                    fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
                  )),
                ]),
              ],
              if (_aiResponse != null) ...[
                const SizedBox(height: 12),
                Divider(color: AppColors.outlineVariant.withOpacity(0.3)),
                const SizedBox(height: 8),
                Row(children: [
                  Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text('Scholarly:', style: TextStyle(
                    fontFamily: 'PlusJakartaSans', fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.primary, letterSpacing: 0.5,
                  )),
                ]),
                const SizedBox(height: 6),
                Text(_aiResponse!, style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 14,
                  color: AppColors.onSurface, height: 1.5,
                )),
              ],
              if (_error != null)
                Text(_error!, style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.error,
                )),
            ]),
          ),
          const Spacer(flex: 1),
        ] else ...[
          // Waveform
          SizedBox(
            height: 80,
            child: _isListening
                ? _WaveformWidget(controller: _waveController)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(7, (i) => Container(
                      width: 4, height: 8, margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(color: AppColors.outlineVariant, borderRadius: BorderRadius.circular(2)),
                    )),
                  ),
          ),
          const Spacer(flex: 1),
        ],

        // Mic button
        GestureDetector(
          onTap: _isProcessing ? null : _onMicTap,
          child: AnimatedBuilder(
            animation: _pulseAnim,
            builder: (context, child) => Transform.scale(
              scale: _isListening ? _pulseAnim.value : 1.0,
              child: child,
            ),
            child: Stack(alignment: Alignment.center, children: [
              if (_isListening)
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (_, __) => Container(
                    width: 140, height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withOpacity(0.1 * (1 - _pulseController.value)),
                    ),
                  ),
                ),
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: _isListening || _isProcessing
                        ? [AppColors.primary, const Color(0xFF3D5520)]
                        : [AppColors.surfaceContainerHigh, AppColors.surfaceContainer],
                  ),
                  boxShadow: [BoxShadow(
                    color: (_isListening || _isProcessing)
                        ? AppColors.primary.withOpacity(0.35)
                        : AppColors.onSurface.withOpacity(0.08),
                    blurRadius: _isListening ? 30 : 16,
                    offset: const Offset(0, 8),
                  )],
                ),
                child: _isProcessing
                    ? Padding(padding: const EdgeInsets.all(32),
                        child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                    : Icon(
                        _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                        color: _isListening ? Colors.white : AppColors.onSurfaceVariant,
                        size: 40,
                      ),
              ),
            ]),
          ),
        ),

        const SizedBox(height: 16),
        Text(
          _isListening ? 'Tap to stop' : 'Tap to speak',
          style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 12,
              color: AppColors.onSurfaceVariant.withOpacity(0.6)),
        ),

        const Spacer(flex: 1),

        // Quick prompts
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            Text('Try asking:', style: TextStyle(
              fontFamily: 'PlusJakartaSans', fontSize: 12,
              color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w600,
            )),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
              children: _quickPrompts.map((cmd) => GestureDetector(
                onTap: _isProcessing ? null : () => _sendMessage(cmd),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                  ),
                  child: Text('"$cmd"', style: TextStyle(
                    fontFamily: 'PlusJakartaSans', fontSize: 12, color: AppColors.onSurfaceVariant,
                  )),
                ),
              )).toList(),
            ),
          ]),
        ),

        const SizedBox(height: 32),
      ]),
    );
  }
}

class _WaveformWidget extends StatelessWidget {
  final AnimationController controller;
  const _WaveformWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(13, (i) {
            final offset = (i / 13) * 2 * pi;
            final height = 20 + 40 * (0.5 + 0.5 * sin(controller.value * 2 * pi + offset));
            return AnimatedContainer(
              duration: const Duration(milliseconds: 50),
              width: 4, height: height,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.5 + 0.5 * (height / 60)),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}
