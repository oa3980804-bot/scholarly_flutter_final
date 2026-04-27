import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/library_api.dart';
import 'flashcards_screen.dart';
import 'exam_questions_screen.dart';

class DocumentWorkspaceScreen extends StatefulWidget {
  final LibraryItem item;
  const DocumentWorkspaceScreen({super.key, required this.item});

  @override
  State<DocumentWorkspaceScreen> createState() => _DocumentWorkspaceScreenState();
}

class _DocumentWorkspaceScreenState extends State<DocumentWorkspaceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _summary;
  bool _isSummarizing = false;
  bool _isLoadingCache = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCached();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCached() async {
    try {
      final cached = await libraryApi.getCachedContent(widget.item.id);
      if (mounted) {
        setState(() {
          _summary = cached['summary'] as String?;
          _isLoadingCache = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingCache = false);
    }
  }

  Future<void> _summarize() async {
    setState(() { _isSummarizing = true; _error = null; });
    try {
      final summary = await libraryApi.summarize(widget.item.id);
      if (mounted) setState(() { _summary = summary; _isSummarizing = false; });
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _isSummarizing = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Connection error.'; _isSummarizing = false; });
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
        title: Text('Document Workspace', style: TextStyle(
          fontFamily: 'Manrope', fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.onSurface,
        )),
        bottom: TabBar(
          controller: _tabController,
          labelStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13, fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13),
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.onSurfaceVariant,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Document'), Tab(text: 'Key Takeaways')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ── Document Tab ────────────────────────────────────────────
          _DocumentTab(item: widget.item),

          // ── Key Takeaways Tab ───────────────────────────────────────
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // AI Summary section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 16),
                    ),
                    const SizedBox(width: 10),
                    Text('AI Summary', style: TextStyle(
                      fontFamily: 'Manrope', fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.onSurface,
                    )),
                  ]),
                  const SizedBox(height: 16),

                  if (_isLoadingCache)
                    Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2))
                  else if (_summary != null)
                    Text(_summary!, style: TextStyle(
                      fontFamily: 'PlusJakartaSans', fontSize: 14, color: AppColors.onSurface, height: 1.6,
                    ))
                  else if (_isSummarizing)
                    Row(children: [
                      SizedBox(width: 18, height: 18,
                          child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
                      const SizedBox(width: 12),
                      Text('AI is analyzing your document...', style: TextStyle(
                        fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
                      )),
                    ])
                  else
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('No summary yet. Generate one with AI.', style: TextStyle(
                        fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
                      )),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(_error!, style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontSize: 12, color: AppColors.error,
                        )),
                      ],
                    ]),

                  if (!_isSummarizing && _summary == null && !_isLoadingCache) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                        label: const Text('Generate Summary'),
                        onPressed: _summarize,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                          textStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                  if (!_isSummarizing && _summary != null) ...[
                    const SizedBox(height: 12),
                    TextButton.icon(
                      icon: Icon(Icons.refresh_rounded, size: 16, color: AppColors.primary),
                      label: Text('Regenerate', style: TextStyle(
                        fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w600,
                        fontSize: 13, color: AppColors.primary,
                      )),
                      onPressed: _summarize,
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 16),

              // Study Tools
              Text('STUDY TOOLS', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceVariant, letterSpacing: 1.5,
              )),
              const SizedBox(height: 12),

              Row(children: [
                Expanded(child: _StudyToolCard(
                  icon: Icons.style_rounded,
                  title: 'Flashcards',
                  subtitle: 'Study with AI-generated cards',
                  color: AppColors.primaryContainer,
                  iconColor: AppColors.primary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => FlashcardsScreen(item: widget.item),
                  )),
                )),
                const SizedBox(width: 12),
                Expanded(child: _StudyToolCard(
                  icon: Icons.quiz_rounded,
                  title: 'Practice Quiz',
                  subtitle: 'Test your understanding',
                  color: AppColors.tertiaryContainer,
                  iconColor: AppColors.tertiary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ExamQuestionsScreen(item: widget.item),
                  )),
                )),
              ]),
              const SizedBox(height: 40),
            ]),
          ),
        ],
      ),
    );
  }
}

// ── Document content tab ────────────────────────────────────────────────────

class _DocumentTab extends StatelessWidget {
  final LibraryItem item;
  const _DocumentTab({required this.item});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Document header card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer.withOpacity(0.4),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                item.itemType == 'pdf' ? Icons.picture_as_pdf_rounded : Icons.description_rounded,
                color: AppColors.onPrimary, size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: TextStyle(
                fontFamily: 'Manrope', fontSize: 16, fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ), maxLines: 2, overflow: TextOverflow.ellipsis),
              if (item.subject != null) ...[
                const SizedBox(height: 4),
                Text(item.subject!, style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 12, color: AppColors.onSurfaceVariant,
                )),
              ],
              if (item.sizeBytes != null) ...[
                const SizedBox(height: 4),
                Text('${(item.sizeBytes! / 1024).toStringAsFixed(1)} KB', style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 11, color: AppColors.onSurfaceVariant,
                )),
              ],
            ])),
          ]),
        ),
        const SizedBox(height: 20),

        // Content
        if (item.content != null && item.content!.isNotEmpty) ...[
          Text('CONTENT', style: TextStyle(
            fontFamily: 'PlusJakartaSans', fontSize: 10, fontWeight: FontWeight.w700,
            color: AppColors.onSurfaceVariant, letterSpacing: 1.5,
          )),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(item.content!, style: TextStyle(
              fontFamily: 'PlusJakartaSans', fontSize: 14, color: AppColors.onSurface, height: 1.7,
            )),
          ),
        ] else ...[
          Center(
            child: Column(children: [
              const SizedBox(height: 40),
              Icon(Icons.description_outlined, color: AppColors.outlineVariant, size: 56),
              const SizedBox(height: 16),
              Text('Document uploaded', style: TextStyle(
                fontFamily: 'Manrope', fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.onSurface,
              )),
              const SizedBox(height: 8),
              Text('Use Key Takeaways tab to get AI analysis', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
              )),
            ]),
          ),
        ],
      ]),
    );
  }
}

// ── Study tool card ─────────────────────────────────────────────────────────

class _StudyToolCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _StudyToolCard({
    required this.icon, required this.title, required this.subtitle,
    required this.color, required this.iconColor, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: iconColor.withOpacity(0.2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(
            fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.onSurface,
          )),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(
            fontFamily: 'PlusJakartaSans', fontSize: 11, color: AppColors.onSurfaceVariant,
          )),
          const SizedBox(height: 12),
          Icon(Icons.arrow_forward_rounded, color: iconColor, size: 18),
        ]),
      ),
    );
  }
}
