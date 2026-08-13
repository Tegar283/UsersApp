import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'detail_page.dart';
import 'package:provider/provider.dart';
import 'favorite_page.dart';

class AllUsersPage extends StatefulWidget {
  const AllUsersPage({Key? key}) : super(key: key);

  @override
  State<AllUsersPage> createState() => _HttpExampleState();
}

class _HttpExampleState extends State<AllUsersPage> {
  List<dynamic> users = [];
  List<dynamic> filteredUsers = [];
  final TextEditingController searchController = TextEditingController();
  bool isLoading = true;
  bool isRefreshing = false;

  Future<void> fetchUsers() async {
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        users = data;
        filteredUsers = users.where((user) {
          final name = user['name'].toString().toLowerCase();
          final email = user['email'].toString().toLowerCase();
          final search = searchController.text.toLowerCase();

          return name.contains(search) || email.contains(search);
        }).toList();

        isLoading = false;
      });
    }
  }

  Future<void> refreshUsers() async {
    setState(() {
      isRefreshing = true;
    });

    await fetchUsers();

    if (!mounted) return;

    setState(() {
      isRefreshing = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  void searchUser(String query) {
    setState(() {
      filteredUsers = users.where((user) {
        final name = user['name'].toString().toLowerCase();
        final email = user['email'].toString().toLowerCase();
        final search = query.toLowerCase();

        return name.contains(search) || email.contains(search);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'UsersApp',
              style: GoogleFonts.roboto(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'All Users',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: isRefreshing ? null : refreshUsers,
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

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: searchController,
                    onChanged: searchUser,
                    decoration: InputDecoration(
                      hintText: 'Search users...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                searchController.clear();
                                searchUser('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: filteredUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_search_outlined,
                                size: 100,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Tidak ada pengguna yang ditemukan',
                                style: GoogleFonts.roboto(
                                  fontSize: 16,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: refreshUsers,
                          child: ListView.separated(
                            itemCount: filteredUsers.length,
                            separatorBuilder: (context, index) {
                              return Divider(
                                height: 1,
                                color: Theme.of(
                                  context,
                                ).colorScheme.outlineVariant,
                              );
                            },
                            itemBuilder: (context, index) {
                              final user = filteredUsers[index];

                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 5,
                                ),
                                title: Text(
                                  user['name'],
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                  ),
                                ),
                                subtitle: Text(
                                  user['email'],
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: const Color.fromARGB(
                                    255,
                                    217,
                                    215,
                                    163,
                                  ),
                                  child: Text(
                                    user['name'][0],
                                    style: const TextStyle(
                                      color: Color.fromARGB(255, 137, 150, 50),
                                    ),
                                  ),
                                ),
                                trailing: Consumer<FavoriteProvider>(
                                  builder: (context, favoriteProvider, child) {
                                    final isFavorite = favoriteProvider
                                        .isFavorite(user['id']);

                                    return IconButton(
                                      onPressed: () {
                                        favoriteProvider.toggleFavorite(user);
                                      },
                                      icon: Icon(
                                        isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: isFavorite
                                            ? const Color(0xFF7A7F22)
                                            : Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                      ),
                                    );
                                  },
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
