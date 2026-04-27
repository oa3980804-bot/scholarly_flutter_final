import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/library_api.dart';
import 'document_workspace_screen.dart';

class KnowledgeRepositoryScreen extends StatefulWidget {
  const KnowledgeRepositoryScreen({super.key});

  @override
  State<KnowledgeRepositoryScreen> createState() => _KnowledgeRepositoryScreenState();
}

class _KnowledgeRepositoryScreenState extends State<KnowledgeRepositoryScreen> {
  List<LibraryItem> _items = [];
  bool _isLoading = true;
  String? _error;
  String _search = '';

  // Color palettes for cards
  static const _cardColors = [
    Color(0xFFD2ECA2), // primary container
    Color(0xFF455a20), // primary dim
    Color(0xFFB6F7F8), // tertiary container
    Color(0xFFEFEEE4), // surface container
    Color(0xFFC8F17A), // secondary container
    Color(0xFF26686A), // tertiary
  ];

  static const _cardTextColors = [
    Color(0xFF32332B),
    Color(0xFFF0FFCF),
    Color(0xFF004D4F),
    Color(0xFF32332B),
    Color(0xFF3F5A00),
    Color(0xFFE1FFFF),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final items = await libraryApi.getItems(search: _search.isEmpty ? null : _search);
      if (mounted) setState(() { _items = items; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  void _showAddNote() {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.outlineVariant, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('Upload to Repository', style: TextStyle(
            fontFamily: 'Manrope', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.onSurface,
          )),
          const SizedBox(height: 20),
          _buildField(titleCtrl, 'Document title', 'Title'),
          const SizedBox(height: 12),
          _buildField(subjectCtrl, 'Subject (e.g. Physics)', 'Subject'),
          const SizedBox(height: 12),
          _buildField(contentCtrl, 'Paste content or notes here...', 'Content', maxLines: 4),
          const SizedBox(height: 12,),
          const PickFileWidget(),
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0,
              ),
              child: Text('Add to Repository', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onPrimary,
              )),
            )),
        ]),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String hint, String label, {int maxLines = 1}) =>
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
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.surface.withOpacity(0.95),
            pinned: true, elevation: 0,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              title: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Knowledge', style: TextStyle(
                  fontFamily: 'Manrope', fontSize: 28, fontWeight: FontWeight.w800,
                  color: AppColors.onSurface, letterSpacing: -0.5, height: 1,
                )),
                Text('Repository', style: TextStyle(
                  fontFamily: 'Manrope', fontSize: 28, fontWeight: FontWeight.w800,
                  color: AppColors.primary, letterSpacing: -0.5, height: 1,
                )),
              ]),
            ),
            expandedHeight: 140,
            actions: [
              IconButton(
                icon: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary, borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.upload_rounded, color: AppColors.onPrimary, size: 20),
                ),
                onPressed: _showAddNote,
              ),
              const SizedBox(width: 16),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(children: [
                // Search
                TextField(
                  onChanged: (v) {
                    setState(() => _search = v);
                    if (v.isEmpty || v.length > 2) _load();
                  },
                  style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search repository...',
                    hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5),
                        fontFamily: 'PlusJakartaSans', fontSize: 15),
                    prefixIcon: Icon(Icons.search_rounded, color: AppColors.onSurfaceVariant.withOpacity(0.6), size: 20),
                    filled: true, fillColor: AppColors.surfaceContainer,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  ),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),

          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_items.isEmpty)
            SliverFillRemaining(
              child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.library_books_outlined, color: AppColors.outlineVariant, size: 56),
                const SizedBox(height: 16),
                Text('Your repository is empty', style: TextStyle(
                  fontFamily: 'Manrope', fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.onSurface,
                )),
                const SizedBox(height: 8),
                Text('Upload documents to build your knowledge base', style: TextStyle(
                  fontFamily: 'PlusJakartaSans', fontSize: 14, color: AppColors.onSurfaceVariant,
                )),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.upload_rounded, size: 18),
                  label: const Text('Upload Document'),
                  onPressed: _showAddNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 0,
                    textStyle: const TextStyle(fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ),
              ])),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    final item = _items[i];
                    final colorIdx = i % _cardColors.length;
                    final bg = _cardColors[colorIdx];
                    final textColor = _cardTextColors[colorIdx];
                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DocumentWorkspaceScreen(item: item))),
                      child: Container(
                        decoration: BoxDecoration(
                          color: bg, borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          // Image/Icon area
                          Expanded(
                            flex: 3,
                            child: Container(
                              decoration: BoxDecoration(
                                color: bg.withOpacity(0.7),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                              ),
                              child: Center(child: Icon(
                                item.itemType == 'pdf' ? Icons.picture_as_pdf_rounded
                                    : item.itemType == 'note' ? Icons.note_rounded
                                    : Icons.description_rounded,
                                color: textColor.withOpacity(0.4),
                                size: 48,
                              )),
                            ),
                          ),
                          // Info area
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Text(item.title, style: TextStyle(
                                  fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w800,
                                  color: textColor, height: 1.2,
                                ), maxLines: 2, overflow: TextOverflow.ellipsis),
                                Row(children: [
                                  if (item.subject != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: textColor.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(item.subject!, style: TextStyle(
                                        fontFamily: 'PlusJakartaSans', fontSize: 9, fontWeight: FontWeight.w700,
                                        color: textColor,
                                      )),
                                    ),
                                  ],
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () async {
                                      try {
                                        final updated = await libraryApi.toggleFavorite(item.id);
                                        setState(() {
                                          final idx = _items.indexWhere((x) => x.id == item.id);
                                          if (idx >= 0) _items[idx] = updated;
                                        });
                                      } catch (_) {}
                                    },
                                    child: Icon(
                                      item.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                                      color: item.isFavorite ? const Color(0xFFFFB300) : textColor.withOpacity(0.4),
                                      size: 18,
                                    ),
                                  ),
                                ]),
                              ]),
                            ),
                          ),
                        ]),
                      ),
                    );
                  },
                  childCount: _items.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}



class PickFileWidget extends StatefulWidget {
  final String title;
  final List<String>? allowedExtensions;
  final void Function(File? file, PlatformFile? platformFile)? onChanged;

  const PickFileWidget({
    super.key,
    this.title = 'Choose file',
    this.allowedExtensions,
    this.onChanged,
  });

  @override
  State<PickFileWidget> createState() => _PickFileWidgetState();
}

class _PickFileWidgetState extends State<PickFileWidget> {
  File? selectedFile;
  PlatformFile? selectedPlatformFile;
  bool isPicking = false;

  Future<void> pickFile() async {
    try {
      setState(() => isPicking = true);

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: widget.allowedExtensions == null || widget.allowedExtensions!.isEmpty
            ? FileType.any
            : FileType.custom,
        allowedExtensions: widget.allowedExtensions,
      );

      if (result == null || result.files.isEmpty) {
        setState(() => isPicking = false);
        return;
      }

      final file = result.files.first;
      if (file.path == null) {
        setState(() => isPicking = false);
        return;
      }

      setState(() {
        selectedPlatformFile = file;
        selectedFile = File(file.path!);
        isPicking = false;
      });

      widget.onChanged?.call(selectedFile, selectedPlatformFile);
    } catch (e) {
      setState(() => isPicking = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
        ),
      );
      print(e);
      print(e);
      print(e);
    }
  }

  void removeFile() {
    setState(() {
      selectedFile = null;
      selectedPlatformFile = null;
    });

    widget.onChanged?.call(null, null);
  }

  String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = selectedPlatformFile != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          if (hasFile)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.insert_drive_file_rounded, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedPlatformFile!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatFileSize(selectedPlatformFile!.size),
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: removeFile,
                    icon: const Icon(Icons.close, color: Colors.red),
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade300,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.upload_file_rounded,
                    size: 34,
                    color: Colors.grey.shade700,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No file selected',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isPicking ? null : pickFile,
              child: Text(isPicking ? 'Picking...' : 'Pick File'),
            ),
          ),
        ],
      ),
    );
  }
}

