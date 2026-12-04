import 'package:flutter/foundation.dart';

import '../models/post.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state daftar post dari JSONPlaceholder.
class PostProvider extends ChangeNotifier {
  final ApiService _apiService;

  PostProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // State
  List<Post> _posts = const [];
  bool _isLoading = false;
  bool _isDataLoaded = false;
  String? _errorMessage;

  // Getter
  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  bool get isDataLoaded => _isDataLoaded;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _posts.isEmpty && !_isLoading && !hasError;

  /// Memuat daftar post dari API.
  Future<void> fetchPosts({bool forceRefresh = false}) async {
    if (_isDataLoaded && !forceRefresh) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _apiService.getPosts();
      _posts = List<Post>.unmodifiable(fetched);
      _isDataLoaded = true;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _posts = const [];
      _isDataLoaded = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memuat ulang daftar post secara paksa.
  Future<void> refresh() async {
    await fetchPosts(forceRefresh: true);
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
