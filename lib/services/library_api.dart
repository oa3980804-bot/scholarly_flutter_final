import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/models.dart';
import 'api_client.dart';
import 'storage_service.dart';

class LibraryApi {
  static LibraryApi? _instance;
  static LibraryApi get instance => _instance ??= LibraryApi._();
  LibraryApi._();

  Future<List<LibraryItem>> getItems({
    int page = 1,
    int perPage = 20,
    String? search,
    String? itemType,
    String? subject,
    bool favoritesOnly = false,
  }) async {
    final body = await api.getPaginated('/library/items', params: {
      'page': page.toString(),
      'per_page': perPage.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (itemType != null) 'item_type': itemType,
      if (subject != null) 'subject': subject,
      if (favoritesOnly) 'favorites_only': 'true',
    });
    final data = body as Map<String, dynamic>;
    return (data['data'] as List<dynamic>)
        .map((e) => LibraryItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<LibraryItem> getItem(String itemId) async {
    final data = await api.get('/library/items/$itemId');
    return LibraryItem.fromJson(data as Map<String, dynamic>);
  }

  Future<List<String>> getSubjects() async {
    final data = await api.get('/library/subjects');
    return (data as List<dynamic>).cast<String>();
  }

  Future<LibraryItem> createNote({
    required String title,
    String? subject,
    String? content,
  }) async {
    final data = await api.post('/library/items', body: {
      'title': title,
      'item_type': 'note',
      if (subject != null) 'subject': subject,
      if (content != null) 'content': content,
    });
    return LibraryItem.fromJson(data as Map<String, dynamic>);
  }

  Future<LibraryItem> toggleFavorite(String itemId) async {
    final data = await api.post('/library/items/$itemId/favorite');
    return LibraryItem.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteItem(String itemId) async {
    await api.delete('/library/items/$itemId');
  }

  // ── AI Features ──────────────────────────────────────────────────────

  Future<String> summarize(String itemId) async {
    final data = await api.post('/library/items/$itemId/summarize');
    return (data as Map<String, dynamic>)['summary'] as String;
  }

  Future<List<Map<String, dynamic>>> generateFlashcards(String itemId) async {
    final data = await api.post('/library/items/$itemId/flashcards');
    final d = data as Map<String, dynamic>;
    return (d['flashcards'] as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> generateQuestions(String itemId) async {
    final data = await api.post('/library/items/$itemId/questions');
    final d = data as Map<String, dynamic>;
    return (d['questions'] as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getCachedContent(String itemId) async {
    final data = await api.get('/library/items/$itemId/cached');
    return data as Map<String, dynamic>;
  }

  Future<LibraryItem> uploadFile({
    required String fileName,
    required List<int> fileBytes,
    String? subject,
  }) async {
    final uri = Uri.parse('${ApiConfig.apiBase}/library/items/upload');
    final req = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer ${StorageService.instance.accessToken ?? ""}'
      ..files.add(http.MultipartFile.fromBytes('file', fileBytes, filename: fileName));
    if (subject != null) req.fields['subject'] = subject;
    final streamed = await req.send();
    final response = await http.Response.fromStream(streamed);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return LibraryItem.fromJson(body['data'] as Map<String, dynamic>);
    }
    throw ApiException(body['message']?.toString() ?? 'Upload failed');
  }
}

final libraryApi = LibraryApi.instance;
