import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/library_api.dart';

class ExamQuestionsScreen extends StatefulWidget {
  final LibraryItem item;
  const ExamQuestionsScreen({super.key, required this.item});

  @override
  State<ExamQuestionsScreen> createState() => _ExamQuestionsScreenState();
}

class _ExamQuestionsScreenState extends State<ExamQuestionsScreen> {
  List<Map<String, dynamic>> _questions = [];
  Map<int, String> _answers = {};
  Map<int, bool> _revealed = {};
  bool _isLoading = true;
  bool _isGenerating = false;
  String? _error;
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _loadCachedOrGenerate();
  }

  Future<void> _loadCachedOrGenerate() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final cached = await libraryApi.getCachedContent(widget.item.id);
      final questions = cached['questions'] as List<dynamic>?;
      if (questions != null && questions.isNotEmpty) {
        setState(() {
          _questions = questions.cast<Map<String, dynamic>>();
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
    setState(() { _isGenerating = true; _isLoading = false; _error = null; _answers = {}; _revealed = {}; _showResults = false; });
    try {
      final questions = await libraryApi.generateQuestions(widget.item.id);
      if (mounted) setState(() { _questions = questions; _isGenerating = false; });
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _isGenerating = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Failed to generate questions.'; _isGenerating = false; });
    }
  }

  int get _score => _questions.asMap().entries.where((e) {
    final ans = _answers[e.key];
    final correct = e.value['answer']?.toString();
    return ans != null && correct != null && ans[0] == correct[0];
  }).length;

  void _submit() {
    if (_answers.length < _questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please answer all ${_questions.length} questions.')));
      return;
    }
    setState(() { _showResults = true; _revealed = {for (int i = 0; i < _questions.length; i++) i: true}; });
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
          Text('Practice Quiz', style: TextStyle(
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
              Text(_isGenerating ? 'AI is generating questions...' : 'Loading...',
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
              : Column(children: [
                  // Score banner (when results shown)
                  if (_showResults)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: _score >= _questions.length * 0.7
                            ? AppColors.primaryContainer
                            : AppColors.error.withOpacity(0.1),
                      ),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(
                          _score >= _questions.length * 0.7 ? Icons.emoji_events_rounded : Icons.school_rounded,
                          color: _score >= _questions.length * 0.7 ? AppColors.primary : AppColors.error,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Score: $_score/${_questions.length}', style: TextStyle(
                            fontFamily: 'Manrope', fontSize: 18, fontWeight: FontWeight.w800,
                            color: AppColors.onSurface,
                          )),
                          Text(
                            _score >= _questions.length * 0.7 ? 'Great job! Keep it up!' : 'Keep studying!',
                            style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 12, color: AppColors.onSurfaceVariant),
                          ),
                        ]),
                        const Spacer(),
                        TextButton(
                          onPressed: () { setState(() { _answers = {}; _revealed = {}; _showResults = false; }); },
                          child: Text('Retry', style: TextStyle(
                            fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w700, color: AppColors.primary,
                          )),
                        ),
                      ]),
                    ),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                      itemCount: _questions.length,
                      itemBuilder: (_, i) {
                        final q = _questions[i];
                        final selectedAns = _answers[i];
                        final correctAns = q['answer']?.toString() ?? '';
                        final isRevealed = _revealed[i] == true;
                        final options = (q['options'] as List<dynamic>? ?? []).cast<String>();

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Container(
                                width: 28, height: 28,
                                decoration: BoxDecoration(
                                  color: isRevealed
                                      ? (selectedAns != null && selectedAns[0] == correctAns[0]
                                          ? AppColors.primaryContainer
                                          : AppColors.error.withOpacity(0.15))
                                      : AppColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(child: Text('${i + 1}', style: TextStyle(
                                  fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w800,
                                  color: isRevealed
                                      ? (selectedAns != null && selectedAns[0] == correctAns[0]
                                          ? AppColors.primary
                                          : AppColors.error)
                                      : AppColors.onSurfaceVariant,
                                ))),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(q['question']?.toString() ?? '', style: TextStyle(
                                fontFamily: 'PlusJakartaSans', fontSize: 14, fontWeight: FontWeight.w700,
                                color: AppColors.onSurface, height: 1.4,
                              ))),
                            ]),
                            const SizedBox(height: 16),

                            // Options
                            ...options.map((option) {
                              final optLetter = option.isNotEmpty ? option[0] : '';
                              final isSelected = selectedAns == option;
                              final isCorrect = optLetter == correctAns[0];

                              Color bgColor = AppColors.surfaceContainer;
                              Color textColor = AppColors.onSurface;
                              if (isRevealed) {
                                if (isCorrect) { bgColor = AppColors.primaryContainer; textColor = AppColors.primary; }
                                else if (isSelected && !isCorrect) { bgColor = AppColors.error.withOpacity(0.1); textColor = AppColors.error; }
                              } else if (isSelected) {
                                bgColor = AppColors.primary.withOpacity(0.1);
                                textColor = AppColors.primary;
                              }

                              return GestureDetector(
                                onTap: isRevealed ? null : () => setState(() => _answers[i] = option),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected && !isRevealed ? AppColors.primary.withOpacity(0.4) : Colors.transparent,
                                    ),
                                  ),
                                  child: Row(children: [
                                    Expanded(child: Text(option, style: TextStyle(
                                      fontFamily: 'PlusJakartaSans', fontSize: 13,
                                      fontWeight: isSelected || (isRevealed && isCorrect) ? FontWeight.w700 : FontWeight.w500,
                                      color: textColor,
                                    ))),
                                    if (isRevealed && isCorrect)
                                      Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
                                    if (isRevealed && isSelected && !isCorrect)
                                      Icon(Icons.cancel_rounded, color: AppColors.error, size: 18),
                                  ]),
                                ),
                              );
                            }),

                            // Explanation
                            if (isRevealed && q['explanation'] != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.tertiaryContainer.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Icon(Icons.lightbulb_outline_rounded, color: AppColors.tertiary, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(q['explanation'].toString(), style: TextStyle(
                                    fontFamily: 'PlusJakartaSans', fontSize: 12,
                                    color: AppColors.onSurface, height: 1.4,
                                  ))),
                                ]),
                              ),
                            ],
                          ]),
                        );
                      },
                    ),
                  ),

                  if (!_showResults)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                            textStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          child: Text('Submit (${_answers.length}/${_questions.length} answered)'),
                        ),
                      ),
                    ),
                ]),
    );
  }
}
