import 'dart:convert';
import '../services/local_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'detail_page.dart';

class FavoriteProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _favoriteUsers = [];

  List<Map<String, dynamic>> get favoriteUsers => _favoriteUsers;

  Future<void> loadFavorites() async {
    final ids = await LocalStorage.getFavoriteIds();

    _favoriteUsers.clear();

    for (final id in ids) {
      _favoriteUsers.add({'id': id});
    }

    notifyListeners();
  }

  bool isFavorite(int userId) {
    return _favoriteUsers.any((user) => user['id'] == userId);
  }

  Future<void> toggleFavorite(Map<String, dynamic> user) async {
    final userId = user['id'];

    final index = _favoriteUsers.indexWhere((item) => item['id'] == userId);

    if (index >= 0) {
      _favoriteUsers.removeAt(index);
    } else {
      _favoriteUsers.add(user);
    }

    final ids = _favoriteUsers.map<int>((user) => user['id'] as int).toList();

    await LocalStorage.saveFavoriteIds(ids);

    notifyListeners();
  }

  Future<void> clearFavorites() async {
    _favoriteUsers.clear();

    await LocalStorage.clearFavorites();

    notifyListeners();
  }

  Future<void> updateFavorites(List<Map<String, dynamic>> favorites) async {
    _favoriteUsers.clear();
    _favoriteUsers.addAll(favorites);

    final ids = _favoriteUsers.map<int>((user) => user['id'] as int).toList();

    await LocalStorage.saveFavoriteIds(ids);

    notifyListeners();
  }
}

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  bool isRefreshing = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshFavorites() async {
    final favoriteProvider = context.read<FavoriteProvider>();

    setState(() {
      isRefreshing = true;
    });

    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/users'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final favoriteIds = favoriteProvider.favoriteUsers
            .map((user) => user['id'])
            .toSet();

        final refreshedFavorites = List<Map<String, dynamic>>.from(
          data.where((user) => favoriteIds.contains(user['id'])),
        );

        favoriteProvider.updateFavorites(refreshedFavorites);
      }
    } finally {
      if (mounted) {
        setState(() {
          isRefreshing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoriteProvider = context.watch<FavoriteProvider>();

    final favorites = favoriteProvider.favoriteUsers;

    final filteredFavorites = favorites.where((user) {
      final name = user['name'].toString().toLowerCase();
      final email = user['email'].toString().toLowerCase();
      final query = searchQuery.toLowerCase();

      return name.contains(query) || email.contains(query);
    }).toList();

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'UsersApp',
              style: GoogleFonts.roboto(
                color: colorScheme.primary,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Favorites',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: isRefreshing ? null : refreshFavorites,
            icon: isRefreshing
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search favorite user...',
                prefixIcon: Icon(
                  Icons.search,
                  color: colorScheme.onSurfaceVariant,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () {
                          searchController.clear();

                          setState(() {
                            searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),

          Expanded(
            child: filteredFavorites.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          searchQuery.isEmpty
                              ? Icons.favorite_border
                              : Icons.person_search_outlined,
                          size: 80,
                          color: colorScheme.onSurfaceVariant,
                        ),

                        const SizedBox(height: 12),
                        Text(
                          searchQuery.isEmpty
                              ? 'Belum ada favorite'
                              : 'Favorite tidak ditemukan',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: refreshFavorites,
                    color: colorScheme.primary,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: filteredFavorites.length,
                      separatorBuilder: (context, index) {
                        return Divider(
                          height: 1,
                          color: colorScheme.outlineVariant,
                        );
                      },
                      itemBuilder: (context, index) {
                        final user = filteredFavorites[index];

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 5,
                          ),

                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFD9D7A3),
                            child: Text(
                              user['name'][0],
                              style: const TextStyle(color: Color(0xFF7A7F22)),
                            ),
                          ),

                          title: Text(
                            user['name'],
                            style: TextStyle(color: colorScheme.onSurface),
                          ),

                          subtitle: Text(
                            user['email'],
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),

                          trailing: IconButton(
                            onPressed: () {
                              favoriteProvider.toggleFavorite(user);
                            },
                            icon: const Icon(
                              Icons.favorite,
                              color: Color(0xFF7A7F22),
                            ),
                          ),

                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DetailPage(userId: user['id']),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
