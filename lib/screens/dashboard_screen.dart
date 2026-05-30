import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Standard JSON Placeholder Dummy Data Model
class DummyPost {
  final int id;
  final String title;
  final String body;

  DummyPost({required this.id, required this.title, required this.body});

  factory DummyPost.fromJson(Map<String, dynamic> json) {
    return DummyPost(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const PostsPage(),
    const LocalProfileCardPage(), // Secure, non-crashing embedded layout page
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0 
              ? "Home Dashboard" 
              : _currentIndex == 1 
                  ? "API Feed Data" 
                  : "User Profile"
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud_sync_outlined),
            activeIcon: Icon(Icons.cloud_sync_rounded),
            label: "API Feed",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

// ------------------ STANDARDIZED HOME PANEL ------------------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xff64748b), fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xff1e293b))),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text("Welcome Back 👋", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xff1e293b))),
        const SizedBox(height: 20),
        _buildStatCard("TOTAL USERS", "1,245", Icons.people_outline, Color(0xff3b82f6)),
        _buildStatCard("ACTIVE SESSIONS", "89 Online", Icons.bolt_rounded, Color(0xff10b981)),
        _buildStatCard("TASKS COMPLETED", "320 Units", Icons.check_circle_outline, Color(0xff6366f1)),
      ],
    );
  }
}

// ------------------ API FEED LIST (PUBLIC API) ------------------
class PostsPage extends StatefulWidget {
  const PostsPage({super.key});

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  late Future<List<DummyPost>> _liveFeedData;

  Future<List<DummyPost>> _fetchDataStream() async {
    final response = await http.get(Uri.parse("https://jsonplaceholder.typicode.com/posts"));
    if (response.statusCode == 200) {
      List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((element) => DummyPost.fromJson(element)).toList();
    }
    throw Exception("Failed to load live data stream.");
  }

  @override
  void initState() {
    super.initState();
    _liveFeedData = _fetchDataStream();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DummyPost>>(
      future: _liveFeedData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xff4f46e5)));
        }
        if (snapshot.hasError) {
          return Center(
            child: OutlinedButton(
              onPressed: () => setState(() => _liveFeedData = _fetchDataStream()),
              child: const Text("Retry Connection"),
            ),
          );
        }

        final dataSet = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: dataSet.length,
          itemBuilder: (context, index) {
            final item = dataSet[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xff1e293b))),
                subtitle: Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xff64748b))),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xfff1f5f9),
                  child: Text("#${item.id}", style: const TextStyle(fontSize: 11, color: Color(0xff4f46e5), fontWeight: FontWeight.bold)),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ------------------ BOX/DIALOG FORMATTED PROFILE PANEL ------------------
class LocalProfileCardPage extends StatelessWidget {
  const LocalProfileCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xffe2e8f0)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff0f172a).withOpacity(0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: const Color(0xff4f46e5).withOpacity(0.1),
                child: const Icon(Icons.person, size: 36, color: Color(0xff4f46e5)),
              ),
              const SizedBox(height: 16),
              const Text(
                "John Doe",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xff1e293b)),
              ),
              const Text(
                "johndoe@example.com",
                style: TextStyle(color: Color(0xff64748b), fontSize: 13),
              ),
              const Divider(height: 32, color: Color(0xffe2e8f0)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem("Assigned Tasks", "142"),
                  _buildStatItem("Completed", "38"),
                  _buildStatItem("Performance", "98%"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xff1e293b))),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xff64748b))),
      ],
    );
  }
}