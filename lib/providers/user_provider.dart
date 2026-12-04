import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state user beserta pencarian dan caching sederhana.
///
/// Class ini menggunakan [ChangeNotifier] untuk memberitahu
/// listener saat state berubah.
class UserProvider extends ChangeNotifier {
  final ApiService _apiService;

  UserProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // State
  List<User> _users = [];
  List<User> _filteredUsers = const [];
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isDataLoaded = false;
  int _fetchCount = 0;
  DateTime? _lastLoadedAt;
  String? _errorMessage;

  // Getter
  /// Daftar user yang sudah difilter sesuai [searchQuery].
  /// Mengembalikan referensi list yang stabil agar [context.select] akurat.
  List<User> get users => _filteredUsers;

  /// Total seluruh user yang dimuat dari API (sebelum difilter).
  int get totalUsersCount => _users.length;

  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isDataLoaded => _isDataLoaded;
  int get fetchCount => _fetchCount;
  DateTime? get lastLoadedAt => _lastLoadedAt;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _filteredUsers.isEmpty && !_isLoading && !hasError;

  void _applyFilter() {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      _filteredUsers = List<User>.unmodifiable(_users);
    } else {
      _filteredUsers = List<User>.unmodifiable(
        _users.where(
          (user) =>
              user.name.toLowerCase().contains(query) ||
              user.email.toLowerCase().contains(query),
        ),
      );
    }
  }

  /// Mengubah kata kunci pencarian dan memfilter daftar user secara real-time.
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  /// Memuat daftar user dari API.
  ///
  /// Jika data sudah pernah dimuat ([isDataLoaded] == true) dan
  /// [forceRefresh] bernilai `false`, method ini tidak melakukan request ulang.
  Future<void> fetchUsers({bool forceRefresh = false}) async {
    if (_isDataLoaded && !forceRefresh) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _apiService.getUsers();
      _isDataLoaded = true;
      _fetchCount++;
      _lastLoadedAt = DateTime.now();
      _errorMessage = null;
      _applyFilter();
    } catch (e) {
      _errorMessage = e.toString();
      _users = [];
      _filteredUsers = const [];
      _isDataLoaded = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memuat ulang data user dari API secara paksa (mengabaikan cache).
  Future<void> refresh() async {
    await fetchUsers(forceRefresh: true);
  }

  /// Menutup resource.
  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
