import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

class DetailPage extends StatefulWidget {
  final int userId;

  const DetailPage({super.key, required this.userId, Object? user});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  dynamic user;
  List posts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final userResponse = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users/${widget.userId}'),
    );

    final postResponse = await http.get(
      Uri.parse(
        'https://jsonplaceholder.typicode.com/posts?userId=${widget.userId}',
      ),
    );

    if (userResponse.statusCode == 200 && postResponse.statusCode == 200) {
      setState(() {
        user = jsonDecode(userResponse.body);
        posts = jsonDecode(postResponse.body);
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('User Detail')),
        body: Column(
          children: [
            const SizedBox(height: 25),
            CircleAvatar(
              radius: 50,
              backgroundColor: const Color.fromARGB(255, 217, 215, 163),
              child: Text(
                user['name'][0],
                style: const TextStyle(
                  color: Color.fromARGB(255, 150, 137, 50),
                  fontSize: 52,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              user['name'],
              style: GoogleFonts.roboto(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              '@${user['username']}',
              style: GoogleFonts.roboto(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TabBar(
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant,
              indicatorColor: Theme.of(context).colorScheme.primary,
              tabs: [
                Tab(text: 'Info'),
                Tab(text: 'Posts'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(25),
                    children: [
                      info(Icons.email_outlined, 'Email', user['email']),
                      info(Icons.phone_outlined, 'Phone', user['phone']),
                      info(Icons.language, 'Website', user['website']),
                      info(
                        Icons.business_outlined,
                        'Company',
                        user['company']['name'],
                      ),
                      info(
                        Icons.location_on_outlined,
                        'Address',
                        '${user['address']['street']}, ${user['address']['city']}',
                      ),
                    ],
                  ),
                  ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: posts.length,
                    separatorBuilder: (context, index) {
                      return Divider(
                        color: Theme.of(context).colorScheme.outlineVariant,
                        height: 1,
                      );
                    },
                    itemBuilder: (context, index) {
                      final post = posts[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post['title'],
                              style: GoogleFonts.roboto(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              post['body'],
                              style: GoogleFonts.roboto(
                                fontSize: 14,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget info(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
