import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/library_api.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<LibraryItem> _items = [];
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load({String? search}) async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final items = await libraryApi.getItems(search: search);
      if (mounted) setState(() { _items = items; _isLoading = false; });
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Connection error.'; _isLoading = false; });
    }
  }

  List<LibraryItem> get _filteredItems {
    final tab = _tabController.index;
    return _items.where((item) {
      final matchSearch = _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchTab = tab == 0 ||
          (tab == 1 && item.itemType == 'note') ||
          (tab == 2 && item.isFavorite);
      return matchSearch && matchTab;
    }).toList();
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'pdf': return Icons.picture_as_pdf_rounded;
      case 'audio': return Icons.headphones_rounded;
      case 'link': return Icons.link_rounded;
      default: return Icons.note_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'pdf': return const Color(0xFFFFE0B2);
      case 'audio': return AppColors.tertiaryContainer;
      case 'link': return AppColors.secondaryContainer;
      default: return AppColors.primaryContainer;
    }
  }

  void _showAddNote() {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.outlineVariant, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('New Note', style: TextStyle(
            fontFamily: 'Manrope', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.onSurface,
          )),
          const SizedBox(height: 16),
          _buildModalField(titleCtrl, 'Note title', 'Title'),
          const SizedBox(height: 12),
          _buildModalField(subjectCtrl, 'Subject (optional)', 'Subject'),
          const SizedBox(height: 12),
          _buildModalField(contentCtrl, 'Write your note...', 'Content', maxLines: 4),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.isEmpty) return;
                Navigator.pop(ctx);
                try {
                  final item = await libraryApi.createNote(
                    title: titleCtrl.text.trim(),
                    subject: subjectCtrl.text.isNotEmpty ? subjectCtrl.text.trim() : null,
                    content: contentCtrl.text.isNotEmpty ? contentCtrl.text.trim() : null,
                  );
                  setState(() => _items.insert(0, item));
                } catch (_) {}
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0,
              ),
              child: Text('Save Note', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onPrimary,
              )),
            )),
        ]),
      ),
    );
  }

  Widget _buildModalField(TextEditingController ctrl, String hint, String label, {int maxLines = 1}) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 10,
          fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 1.2)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl, maxLines: maxLines,
        style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5), fontFamily: 'PlusJakartaSans', fontSize: 15),
          filled: true, fillColor: AppColors.surfaceContainer,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    ]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Library', style: TextStyle(
          fontFamily: 'Manrope', fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.onSurface,
        )),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: AppColors.primary, size: 28),
            onPressed: _showAddNote,
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            labelStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13, fontWeight: FontWeight.w700),
            unselectedLabelStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13),
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.onSurfaceVariant,
            indicatorColor: AppColors.primary,
            tabs: const [Tab(text: 'All'), Tab(text: 'Notes'), Tab(text: 'Favorites')],
          ),
        ),
      ),
      body: Column(children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: TextField(
            onChanged: (v) {
              setState(() => _searchQuery = v);
              if (v.isEmpty || v.length > 2) _load(search: v.isEmpty ? null : v);
            },
            style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
            decoration: InputDecoration(
              hintText: 'Search library...',
              hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5), fontFamily: 'PlusJakartaSans', fontSize: 15),
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.onSurfaceVariant.withOpacity(0.6), size: 20),
              filled: true, fillColor: AppColors.surfaceContainer,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
          ),
        ),

        Expanded(child: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5))
          : _error != null
              ? Center(child: Text(_error!, style: TextStyle(color: AppColors.error, fontFamily: 'PlusJakartaSans')))
              : _filteredItems.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.menu_book_outlined, color: AppColors.outlineVariant, size: 48),
                      const SizedBox(height: 12),
                      Text('Nothing here yet', style: TextStyle(
                        fontFamily: 'PlusJakartaSans', fontSize: 16, color: AppColors.onSurfaceVariant,
                      )),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        icon: Icon(Icons.add_rounded, color: AppColors.primary, size: 18),
                        label: Text('Add a note', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w600, color: AppColors.primary,
                        )),
                        onPressed: _showAddNote,
                      ),
                    ]))
                  : RefreshIndicator(
                      onRefresh: _load, color: AppColors.primary,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        itemCount: _filteredItems.length,
                        itemBuilder: (_, i) {
                          final item = _filteredItems[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
                            ),
                            child: Row(children: [
                              Container(
                                width: 44, height: 44,
                                decoration: BoxDecoration(
                                  color: _colorForType(item.itemType),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(_iconForType(item.itemType), color: AppColors.primary, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(item.title, style: TextStyle(
                                  fontFamily: 'PlusJakartaSans', fontSize: 14,
                                  fontWeight: FontWeight.w700, color: AppColors.onSurface,
                                ), maxLines: 1, overflow: TextOverflow.ellipsis),
                                if (item.subject != null) ...[
                                  const SizedBox(height: 2),
                                  Text(item.subject!, style: TextStyle(
                                    fontFamily: 'PlusJakartaSans', fontSize: 12, color: AppColors.onSurfaceVariant,
                                  )),
                                ],
                              ])),
                              IconButton(
                                icon: Icon(
                                  item.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                                  color: item.isFavorite ? const Color(0xFFFFB300) : AppColors.outlineVariant,
                                  size: 20,
                                ),
                                onPressed: () async {
                                  try {
                                    final updated = await libraryApi.toggleFavorite(item.id);
                                    setState(() {
                                      final idx = _items.indexWhere((x) => x.id == item.id);
                                      if (idx >= 0) _items[idx] = updated;
                                    });
                                  } catch (_) {}
                                },
                              ),
                            ]),
                          );
                        },
                      ),
                    ),
        ),
      ]),
    );
  }
}
