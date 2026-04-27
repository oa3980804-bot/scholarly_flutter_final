import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/library_api.dart';

class FlashcardsScreen extends StatefulWidget {
  final LibraryItem item;
  const FlashcardsScreen({super.key, required this.item});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _cards = [];
  int _currentIndex = 0;
  bool _isFlipped = false;
  bool _isLoading = true;
  bool _isGenerating = false;
  String? _error;
  late AnimationController _flipCtrl;
  late Animation<double> _flipAnim;

  @override
  void initState() {
    super.initState();
    _flipCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _flipAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _flipCtrl, curve: Curves.easeInOut));
    _loadCachedOrGenerate();
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCachedOrGenerate() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final cached = await libraryApi.getCachedContent(widget.item.id);
      final flashcards = cached['flashcards'] as List<dynamic>?;
      if (flashcards != null && flashcards.isNotEmpty) {
        setState(() {
          _cards = flashcards.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      } else {
        await _generate();
      }
    } catch (_) {
      await _generate();
    }
  }

  Future<void> _generate() async {
    setState(() { _isGenerating = true; _isLoading = false; _error = null; });
    try {
      final cards = await libraryApi.generateFlashcards(widget.item.id);
      if (mounted) setState(() { _cards = cards; _isGenerating = false; });
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _isGenerating = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Failed to generate flashcards.'; _isGenerating = false; });
    }
  }

  void _flip() {
    if (_isFlipped) {
      _flipCtrl.reverse();
    } else {
      _flipCtrl.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  void _next() {
    if (_currentIndex < _cards.length - 1) {
      setState(() { _currentIndex++; _isFlipped = false; });
      _flipCtrl.reset();
    }
  }

  void _prev() {
    if (_currentIndex > 0) {
      setState(() { _currentIndex--; _isFlipped = false; });
      _flipCtrl.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: AppColors.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Flashcards', style: TextStyle(
            fontFamily: 'Manrope', fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.onSurface,
          )),
          Text(widget.item.title, style: TextStyle(
            fontFamily: 'PlusJakartaSans', fontSize: 11, color: AppColors.onSurfaceVariant,
          ), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
        actions: [
          if (!_isGenerating && !_isLoading)
            IconButton(
              icon: Icon(Icons.refresh_rounded, color: AppColors.primary),
              onPressed: _generate,
            ),
        ],
      ),
      body: _isLoading || _isGenerating
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5),
              const SizedBox(height: 16),
              Text(_isGenerating ? 'AI is generating flashcards...' : 'Loading...',
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14, color: AppColors.onSurfaceVariant)),
            ]))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
                  const SizedBox(height: 16),
                  Text(_error!, style: TextStyle(color: AppColors.error, fontFamily: 'PlusJakartaSans')),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _generate, child: const Text('Try Again'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary)),
                ]))
              : _cards.isEmpty
                  ? Center(child: Text('No flashcards available', style: TextStyle(
                      fontFamily: 'PlusJakartaSans', color: AppColors.onSurfaceVariant)))
                  : Column(children: [
                      // Progress indicator
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        child: Row(children: [
                          Text('${_currentIndex + 1} of ${_cards.length}', style: TextStyle(
                            fontFamily: 'PlusJakartaSans', fontSize: 13,
                            fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant,
                          )),
                          const SizedBox(width: 12),
                          Expanded(child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (_currentIndex + 1) / _cards.length,
                              backgroundColor: AppColors.surfaceContainer,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                              minHeight: 6,
                            ),
                          )),
                        ]),
                      ),

                      // Flashcard
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: GestureDetector(
                            onTap: _flip,
                            child: AnimatedBuilder(
                              animation: _flipAnim,
                              builder: (_, child) {
                                final angle = _flipAnim.value * 3.14159;
                                final showFront = _flipAnim.value < 0.5;
                                return Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.001)
                                    ..rotateY(angle),
                                  child: showFront
                                      ? _buildCard(
                                          label: 'QUESTION',
                                          text: _cards[_currentIndex]['front']?.toString() ?? '',
                                          isBack: false,
                                        )
                                      : Transform(
                                          alignment: Alignment.center,
                                          transform: Matrix4.identity()..rotateY(3.14159),
                                          child: _buildCard(
                                            label: 'ANSWER',
                                            text: _cards[_currentIndex]['back']?.toString() ?? '',
                                            isBack: true,
                                          ),
                                        ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      // Hint
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text('Tap card to flip', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 12,
                          color: AppColors.onSurfaceVariant.withOpacity(0.6),
                        )),
                      ),

                      // Navigation
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                        child: Row(children: [
                          Expanded(child: OutlinedButton.icon(
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                            label: const Text('Previous'),
                            onPressed: _currentIndex > 0 ? _prev : null,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              side: BorderSide(color: AppColors.primary.withOpacity(0.4)),
                              foregroundColor: AppColors.primary,
                              textStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w700),
                            ),
                          )),
                          const SizedBox(width: 12),
                          Expanded(child: ElevatedButton.icon(
                            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                            label: Text(_currentIndex < _cards.length - 1 ? 'Next' : 'Done'),
                            onPressed: _currentIndex < _cards.length - 1
                                ? _next
                                : () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                              textStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w700),
                            ),
                          )),
                        ]),
                      ),
                    ]),
    );
  }

  Widget _buildCard({required String label, required String text, required bool isBack}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isBack ? AppColors.primary : AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(
          color: (isBack ? AppColors.primary : AppColors.onSurface).withOpacity(0.1),
          blurRadius: 20, offset: const Offset(0, 8),
        )],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isBack ? AppColors.onPrimary.withOpacity(0.2) : AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(label, style: TextStyle(
              fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w700,
              color: isBack ? AppColors.onPrimary : AppColors.primary,
              letterSpacing: 1.5,
            )),
          ),
          const SizedBox(height: 32),
          Text(text, textAlign: TextAlign.center, style: TextStyle(
            fontFamily: 'Manrope', fontSize: 18, fontWeight: FontWeight.w700,
            color: isBack ? AppColors.onPrimary : AppColors.onSurface,
            height: 1.5,
          )),
        ]),
      ),
    );
  }
}
