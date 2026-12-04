import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../widgets/user_card.dart';
import 'post_list_screen.dart';
import 'user_detail_screen.dart';

/// Halaman untuk menampilkan daftar user dari API.
///
/// Halaman ini menggunakan [context.select] agar hanya widget yang
/// bergantung pada state tertentu yang melakukan rebuild, dilengkapi
/// fitur pencarian real-time, navigasi ke detail user & posts, serta caching.
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Muat data setelah frame pertama (akan menggunakan cache bila sudah dimuat)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengguna'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.article_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PostListScreen(),
                ),
              );
            },
            tooltip: 'Daftar Postingan',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<UserProvider>().fetchUsers(forceRefresh: true);
            },
            tooltip: 'Force Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _SearchField(controller: _searchController),
          ),
          const _CacheStatusBar(),
          const Expanded(
            child: _UserListContent(),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;

  const _SearchField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final hasQuery = context.select(
      (UserProvider p) => p.searchQuery.isNotEmpty,
    );

    return TextField(
      controller: controller,
      onChanged: (value) {
        context.read<UserProvider>().setSearchQuery(value);
      },
      decoration: InputDecoration(
        hintText: 'Cari berdasarkan nama atau email...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: hasQuery
            ? IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Hapus pencarian',
                onPressed: () {
                  controller.clear();
                  context.read<UserProvider>().setSearchQuery('');
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }
}

class _CacheStatusBar extends StatelessWidget {
  const _CacheStatusBar();

  @override
  Widget build(BuildContext context) {
    final isDataLoaded = context.select((UserProvider p) => p.isDataLoaded);
    final isLoading = context.select((UserProvider p) => p.isLoading);
    final fetchCount = context.select((UserProvider p) => p.fetchCount);
    final visibleCount = context.select((UserProvider p) => p.users.length);
    final totalCount = context.select((UserProvider p) => p.totalUsersCount);

    final statusText = isDataLoaded
        ? 'Cache aktif ($visibleCount/$totalCount user • Fetch #$fetchCount)'
        : 'Belum ada data di cache';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(
            isDataLoaded ? Icons.cached : Icons.cloud_off_outlined,
            size: 16,
            color: isDataLoaded ? Colors.deepPurple : Colors.grey,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              statusText,
              style: TextStyle(
                fontSize: 12,
                color: isDataLoaded ? Colors.deepPurple : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          OutlinedButton.icon(
            onPressed: isLoading
                ? null
                : () {
                    context.read<UserProvider>().fetchUsers(forceRefresh: true);
                  },
            icon: const Icon(Icons.sync, size: 16),
            label: const Text('Force Refresh'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserListContent extends StatelessWidget {
  const _UserListContent();

  @override
  Widget build(BuildContext context) {
    // Loading state via context.select (Latihan 3)
    final isLoading = context.select((UserProvider p) => p.isLoading);
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memuat data...'),
          ],
        ),
      );
    }

    // Error state via context.select
    final errorMessage = context.select((UserProvider p) => p.errorMessage);
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<UserProvider>().fetchUsers(forceRefresh: true);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // Users state via context.select (Latihan 3)
    final users = context.select((UserProvider p) => p.users);
    final searchQuery = context.select((UserProvider p) => p.searchQuery);

    if (users.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            searchQuery.trim().isNotEmpty
                ? 'Pengguna dengan kata kunci "$searchQuery" tidak ditemukan'
                : 'Tidak ada data pengguna',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<UserProvider>().refresh(),
      child: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return UserCard(
            user: user,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserDetailScreen(user: user),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
