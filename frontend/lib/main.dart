
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'login_page.dart';
import 'register_page.dart';

void main() {
  runApp(const NewsHubApp());
}

class NewsHubApp extends StatelessWidget {
  const NewsHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NewsHub',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B87),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class Article {
  final int id;
  final String title;
  final String category;
  final String date;
  final String description;
  final IconData icon;
  final Color color;

  const Article({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.description,
    required this.icon,
    required this.color,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: int.parse(json['id'].toString()),
      title: json['title'] ?? '',
      category: json['category'] ?? 'Umum',
      date: json['created_at'] ?? '',
      description: json['content'] ?? '',
      icon: Icons.article_outlined,
      color: const Color(0xFF176B87),
    );
  }
}

const categories = [
  'Semua',
  'Teknologi',
  'Pendidikan',
  'Kesehatan',
  'Olahraga',
  'Hiburan',
];

// ======================================================
// HOME PAGE
// ======================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String selectedCategory = 'Semua';
  String searchQuery = '';

  Map<String, dynamic>? currentUser;

  late Future<List<Article>> futureArticles;

  final List<String> memberMenus = [
    'Beranda',
    'Bookmark',
    'Akun',
  ];

  final List<String> adminMenus = [
    'Dashboard',
    'Berita',
    'Kategori',
    'Moderasi',
    'Akun',
  ];

  @override
  void initState() {
    super.initState();
    futureArticles = loadArticles();
    loadCurrentUser();
  }

  bool get isAdmin => currentUser?['role'] == 'admin';

  List<String> get activeMenus =>
      isAdmin ? adminMenus : memberMenus;

  Future<List<Article>> loadArticles() async {
    final data = await ApiService.getArticles();

    return data
        .map((json) => Article.fromJson(json))
        .toList();
  }

  Future<void> loadCurrentUser() async {
    try {
      final token = await ApiService.getToken();

      if (token == null) {
        if (mounted) {
          setState(() {
            currentUser = null;
            selectedIndex = 0;
          });
        }
        return;
      }

      final profile = await ApiService.getProfile();

      if (mounted) {
        setState(() {
          currentUser = profile;
          selectedIndex = 0;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          currentUser = null;
          selectedIndex = 0;
        });
      }
    }
  }

  void onNavigationTap(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void handleAuthChanged() {
    loadCurrentUser();

    setState(() {
      selectedIndex = 0;
    });
  }

  List<Article> filterArticles(List<Article> articles) {
    return articles.where((article) {
      final matchesCategory =
          selectedCategory == 'Semua' ||
          article.category == selectedCategory;

      final matchesSearch = article.title
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> refreshArticles() async {
    setState(() {
      futureArticles = loadArticles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = isAdmin
        ? [
            const AdminDashboardPage(),
            const AdminFeaturePage(
              title: 'Kelola Berita',
              description: 'Kelola berita NewsHub.',
              icon: Icons.article_outlined,
            ),
            const AdminFeaturePage(
              title: 'Kelola Kategori',
              description: 'Kelola kategori berita.',
              icon: Icons.category_outlined,
            ),
            const AdminFeaturePage(
              title: 'Moderasi Komentar',
              description: 'Periksa dan moderasi komentar.',
              icon: Icons.comment_outlined,
            ),
            AccountPage(
              onAuthChanged: handleAuthChanged,
            ),
          ]
        : [
            buildHomePage(),
            const BookmarkPage(),
            AccountPage(
              onAuthChanged: handleAuthChanged,
            ),
          ];

    if (selectedIndex >= pages.length) {
      selectedIndex = 0;
    }

    final icons = isAdmin
        ? [
            Icons.dashboard_outlined,
            Icons.article_outlined,
            Icons.category_outlined,
            Icons.comment_outlined,
            Icons.person_outline,
          ]
        : [
            Icons.home_outlined,
            Icons.bookmark_border,
            Icons.person_outline,
          ];

    final selectedIcons = isAdmin
        ? [
            Icons.dashboard,
            Icons.article,
            Icons.category,
            Icons.comment,
            Icons.person,
          ]
        : [
            Icons.home,
            Icons.bookmark,
            Icons.person,
          ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(
              Icons.newspaper_rounded,
              color: Color(0xFF176B87),
              size: 30,
            ),
            SizedBox(width: 8),
            Text(
              'NewsHub',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF176B87),
                fontSize: 23,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onNavigationTap,
        destinations: List.generate(
          activeMenus.length,
          (index) {
            return NavigationDestination(
              icon: Icon(icons[index]),
              selectedIcon: Icon(selectedIcons[index]),
              label: activeMenus[index],
            );
          },
        ),
      ),
    );
  }

  Widget buildHomePage() {
    return FutureBuilder<List<Article>>(
      future: futureArticles,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 45),
                  const SizedBox(height: 12),
                  const Text(
                    'Gagal memuat berita.',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: refreshArticles,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final allArticles = snapshot.data ?? [];
        final filteredArticles =
            filterArticles(allArticles);

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Selamat datang di NewsHub!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Temukan berita dan informasi terbaru hari ini.',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 22),
            TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari berita...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Kategori',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];

                  return ChoiceChip(
                    label: Text(category),
                    selected:
                        selectedCategory == category,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Berita Pilihan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (allArticles.isNotEmpty)
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  openArticle(
                    context,
                    allArticles.first,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF176B87),
                        Color(0xFF10465E),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        allArticles.first.category
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        allArticles.first.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Baca selengkapnya',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 25),
            const Text(
              'Berita Terbaru',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (filteredArticles.isEmpty)
              const Padding(
                padding: EdgeInsets.all(25),
                child: Center(
                  child: Text(
                    'Berita tidak ditemukan.',
                  ),
                ),
              )
            else
              ...filteredArticles.map(
                (article) => ArticleCard(
                  article: article,
                ),
              ),
          ],
        );
      },
    );
  }
}

// ======================================================
// ARTICLE CARD
// ======================================================

class ArticleCard extends StatelessWidget {
  final Article article;

  const ArticleCard({
    super.key,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => openArticle(context, article),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  color: article.color.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  article.icon,
                  size: 38,
                  color: article.color,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.category.toUpperCase(),
                      style: TextStyle(
                        color: article.color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      article.date,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void openArticle(
  BuildContext context,
  Article article,
) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ArticleDetailPage(
        article: article,
      ),
    ),
  );
}

// ======================================================
// ARTICLE DETAIL
// ======================================================

class ArticleDetailPage extends StatefulWidget {
  final Article article;

  const ArticleDetailPage({
    super.key,
    required this.article,
  });

  @override
  State<ArticleDetailPage> createState() =>
      _ArticleDetailPageState();
}

class _ArticleDetailPageState
    extends State<ArticleDetailPage> {
  late Future<Map<String, dynamic>> futureDetail;

  @override
  void initState() {
    super.initState();
    futureDetail =
        ApiService.getArticleDetail(widget.article.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Berita'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: futureDetail,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 50,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal memuat detail berita',
                    ),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          futureDetail =
                              ApiService.getArticleDetail(
                            widget.article.id,
                          );
                        });
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Berita tidak ditemukan'),
            );
          }

          final detail = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                height: 190,
                decoration: BoxDecoration(
                  color: widget.article.color.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  widget.article.icon,
                  size: 75,
                  color: widget.article.color,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                (detail['category'] ?? 'Umum')
                    .toString()
                    .toUpperCase(),
                style: TextStyle(
                  color: widget.article.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                detail['title'] ?? '',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                detail['created_at'] ?? '',
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                detail['content'] ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Penulis: ${detail['author'] ?? 'Tidak diketahui'}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Komentar: ${detail['comment_count'] ?? 0}',
              ),
              Text(
                'Like: ${detail['like_count'] ?? 0}  |  '
                'Dislike: ${detail['dislike_count'] ?? 0}',
              ),
            ],
          );
        },
      ),
    );
  }
}

// ======================================================
// BOOKMARK PAGE SEMENTARA
// ======================================================

class BookmarkPage extends StatelessWidget {
  const BookmarkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border,
              size: 65,
              color: Color(0xFF176B87),
            ),
            SizedBox(height: 15),
            Text(
              'Bookmark',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Berita yang kamu simpan akan muncul di sini.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// ADMIN DASHBOARD - TERHUBUNG KE API
// ======================================================

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() =>
      _AdminDashboardPageState();
}

class _AdminDashboardPageState
    extends State<AdminDashboardPage> {
  late Future<Map<String, dynamic>> futureStats;

  @override
  void initState() {
    super.initState();
    futureStats = ApiService.getAdminStats();
  }

  Future<void> refreshStats() async {
    setState(() {
      futureStats = ApiService.getAdminStats();
    });

    await futureStats;
  }

  Widget buildStatCard({
    required String title,
    required dynamic value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 27,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              value?.toString() ?? '0',
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: futureStats,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 50,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Gagal memuat statistik Dashboard',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: refreshStats,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final stats = snapshot.data ?? {};

        return RefreshIndicator(
          onRefresh: refreshStats,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Dashboard Admin',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Selamat datang di panel pengelolaan NewsHub.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Statistik NewsHub',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  buildStatCard(
                    title: 'Total Berita',
                    value: stats['articles'],
                    icon: Icons.article_outlined,
                    color: const Color(0xFF176B87),
                  ),
                  buildStatCard(
                    title: 'Total Kategori',
                    value: stats['categories'],
                    icon: Icons.category_outlined,
                    color: Colors.orange,
                  ),
                  buildStatCard(
                    title: 'Total Komentar',
                    value: stats['comments'],
                    icon: Icons.comment_outlined,
                    color: Colors.green,
                  ),
                  buildStatCard(
                    title: 'Total Reaksi',
                    value: stats['reactions'],
                    icon: Icons.thumb_up_alt_outlined,
                    color: Colors.purple,
                  ),
                  buildStatCard(
                    title: 'Total Member',
                    value: stats['members'],
                    icon: Icons.people_outline,
                    color: Colors.teal,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: refreshStats,
                icon: const Icon(Icons.refresh),
                label: const Text('Perbarui Statistik'),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================================
// ADMIN FEATURE SEMENTARA
// ======================================================

class AdminFeaturePage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const AdminFeaturePage({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 65,
              color: const Color(0xFF176B87),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// ACCOUNT PAGE
// ======================================================

class AccountPage extends StatefulWidget {
  final VoidCallback onAuthChanged;

  const AccountPage({
    super.key,
    required this.onAuthChanged,
  });

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late Future<Map<String, dynamic>?> futureProfile;

  @override
  void initState() {
    super.initState();
    futureProfile = loadProfile();
  }

  Future<Map<String, dynamic>?> loadProfile() async {
    final token = await ApiService.getToken();

    if (token == null) {
      return null;
    }

    return ApiService.getProfile();
  }

  Future<void> refreshProfile() async {
    setState(() {
      futureProfile = loadProfile();
    });
  }

  Future<void> openLogin() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
    );

    if (result == true && mounted) {
      await refreshProfile();
      widget.onAuthChanged();
    }
  }

  Future<void> openRegister() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const RegisterPage(),
      ),
    );

    if (result == true && mounted) {
      await openLogin();
    }
  }

  Future<void> handleLogout() async {
    try {
      await ApiService.logout();

      if (!mounted) return;

      await refreshProfile();
      widget.onAuthChanged();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berhasil logout'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst(
              'Exception: ',
              '',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: futureProfile,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat profil'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: refreshProfile,
                    child: const Text('Coba Lagi'),
                  ),
                  TextButton(
                    onPressed: handleLogout,
                    child: const Text('Logout'),
                  ),
                ],
              ),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return buildGuestAccount();
        }

        return buildLoggedInAccount(user);
      },
    );
  }

  Widget buildGuestAccount() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 420,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_circle_outlined,
                size: 90,
                color: Color(0xFF176B87),
              ),
              const SizedBox(height: 18),
              const Text(
                'Selamat Datang!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Login atau daftar untuk menggunakan fitur NewsHub.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: openLogin,
                  child: const Text('Login'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: openRegister,
                  child: const Text('Register'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLoggedInAccount(
    Map<String, dynamic> user,
  ) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 48,
          backgroundColor: Color(0xFF176B87),
          child: Icon(
            Icons.person,
            size: 55,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          user['name'] ?? 'Pengguna NewsHub',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          user['email'] ?? '',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 30),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(
              Icons.person_outline,
              color: Color(0xFF176B87),
            ),
            title: const Text('Nama'),
            subtitle: Text(user['name'] ?? '-'),
          ),
        ),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(
              Icons.email_outlined,
              color: Color(0xFF176B87),
            ),
            title: const Text('Email'),
            subtitle: Text(user['email'] ?? '-'),
          ),
        ),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(
              Icons.verified_user_outlined,
              color: Color(0xFF176B87),
            ),
            title: const Text('Role'),
            subtitle: Text(user['role'] ?? 'member'),
          ),
        ),
        const SizedBox(height: 25),
        ElevatedButton.icon(
          onPressed: handleLogout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade50,
            foregroundColor: Colors.red,
            padding: const EdgeInsets.all(15),
          ),
        ),
      ],
    );
  }
}
