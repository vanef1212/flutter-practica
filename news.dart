import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:shimmer/shimmer.dart'; // Removed: Package not resolved
// import 'package:pull_to_refresh/pull_to_refresh.dart'; // Removed: Package not resolved

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Новости в реальном времени',
      theme: ThemeData(
        primarySwatch: Colors.green,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: const NewsHomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Модель новости
class NewsArticle {
  final String id;
  final String title;
  final String description;
  final String url;
  final String imageUrl;
  final DateTime publishedAt;
  final String source;
  final String author;
  final String category;

  NewsArticle({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    required this.imageUrl,
    required this.publishedAt,
    required this.source,
    required this.author,
    required this.category,
  });

  static List<NewsArticle> get demoArticles {
    final List<String> images = [
      'https://images.unsplash.com/photo-1588681664899-f142ff2dc9b1?w=800',
      'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=800',
      'https://images.unsplash.com/photo-1504711434969-e33886168f5c?w=800',
      'https://images.unsplash.com/photo-1586339949916-3e9457bef6d3?w=800',
      'https://images.unsplash.com/photo-1515378791036-0648a3ef77b2?w=800',
    ];

    return List.generate(15, (index) {
      final categories = ['Технологии', 'Политика', 'Спорт', 'Экономика', 'Наука'];
      final sources = ['РИА Новости', 'ТАСС', 'Коммерсант', 'Ведомости', 'РБК'];
      final authors = ['Иван Петров', 'Алексей Смирнов', 'Мария Иванова', 'Сергей Кузнецов'];

      return NewsArticle(
        id: (index + 1).toString(),
        title: _generateNewsTitle(index),
        description: _generateNewsDescription(index),
        url: 'https://news.example.com/article/${index + 1}',
        imageUrl: images[index % images.length],
        publishedAt: DateTime.now().subtract(Duration(hours: Random().nextInt(48))),
        source: sources[index % sources.length],
        author: authors[index % authors.length],
        category: categories[index % categories.length],
      );
    });
  }

  static String _generateNewsTitle(int index) {
    final titles = [
      'Новые санкции против России вступили в силу',
      'Курс доллара обновил максимум',
      'Ученые обнаружили новую экзопланету',
      'ЦБ повысил ключевую ставку',
      'Запущен новый спутник для мониторинга климата',
      'В России представлен новый электромобиль',
      'Кибератака на крупный банк: что известно',
      'Новые правила для такси вступят в силу с завтрашнего дня',
      'ИИ поможет диагностировать рак на ранней стадии',
      'Криптовалюты показали рекордный рост',
      'Состоялась встреча глав государств',
      'Новый закон о цифровых активах',
      'Матч чемпионата мира завершился победой российской сборной',
      'Открыта новая станция метро',
      'Прорыв в лечении редкого заболевания',
    ];
    return titles[index % titles.length];
  }

  static String _generateNewsDescription(int index) {
    final descriptions = [
      'Международное сообщество ввело новые ограничительные меры',
      'Американская валюта продолжает укрепляться на мировых рынках',
      'Планета находится в зоне обитаемости своей звезды',
      'Решение принято для борьбы с инфляцией',
      'Спутник будет отслеживать изменение климата по всему миру',
      'Производитель обещает запас хода до 500 км на одной зарядке',
      'Специалисты работают над восстановлением систем',
      'Таксистам потребуется пройти дополнительное обучение',
      'Нейросеть показала точность в 95% при анализе снимков',
      'Рост составил более 20% за последние сутки',
      'Лидеры обсудили вопросы международной безопасности',
      'Закон регулирует обращение цифровых финансовых активов',
      'Спортсмены показали выдающийся результат в финальном матче',
      'Станция оснащена современным оборудованием и доступна для маломобильных граждан',
      'Ученые разработали инновационный метод терапии',
    ];
    return descriptions[index % descriptions.length];
  }
}

// Главный экран
class NewsHomeScreen extends StatefulWidget {
  const NewsHomeScreen({super.key});

  @override
  State<NewsHomeScreen> createState() => _NewsHomeScreenState();
}

class _NewsHomeScreenState extends State<NewsHomeScreen> {
  // final RefreshController _refreshController = RefreshController(); // Removed: RefreshController not found
  final PageController _pageController = PageController();

  List<NewsArticle> _articles = [];
  List<NewsArticle> _featuredArticles = [];
  bool _isLoading = true;
  String _selectedCategory = 'Все';
  final List<String> _categories = ['Все', 'Технологии', 'Политика', 'Спорт', 'Экономика', 'Наука'];
  int _currentPage = 0;
  Timer? _carouselTimer;

  @override
  void initState() {
    super.initState();
    _loadNews();
    _startCarouselTimer();
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startCarouselTimer() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_featuredArticles.isNotEmpty) {
        final nextPage = (_currentPage + 1) % _featuredArticles.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        setState(() {
          _currentPage = nextPage;
        });
      }
    });
  }

  Future<void> _loadNews() async {
    setState(() => _isLoading = true);

    // Имитация загрузки
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _articles = NewsArticle.demoArticles;
      _featuredArticles = NewsArticle.demoArticles.take(5).toList();
      _isLoading = false;
    });

    // _refreshController.refreshCompleted(); // Removed: _refreshController not found
  }

  // Removed: _onRefresh method not used after SmartRefresher removal
  // void _onRefresh() async {
  //   await _loadNews();
  // }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не удалось открыть ссылку'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Новости в реальном времени'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
            },
            tooltip: 'Поиск',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNews,
            tooltip: 'Обновить',
          ),
        ],
      ),
      // body: SmartRefresher( // Replaced with SingleChildScrollView
      //   controller: _refreshController,
      //   onRefresh: _onRefresh,
      //   header: const ClassicHeader(),
      body: SingleChildScrollView( // Using SingleChildScrollView as a replacement
        child: Column(
          children: [
            // Категории
            _buildCategorySelector(),

            // Главные новости (PageView вместо CarouselSlider)
            if (_featuredArticles.isNotEmpty && !_isLoading)
              _buildFeaturedNews(),

            // Список новостей
            _isLoading
                ? _buildShimmerLoader()
                : _buildNewsList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadNews,
        tooltip: 'Обновить новости',
        child: const Icon(Icons.autorenew),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = category;
                  // Здесь можно добавить фильтрацию
                });
              },
              backgroundColor: isSelected ? Colors.blue : Colors.grey[200],
              selectedColor: Colors.blue,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedNews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Главные новости',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Карусель на основе PageView
        SizedBox(
          height: 220,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: _featuredArticles.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final article = _featuredArticles[index];
                  return GestureDetector(
                    onTap: () => _launchUrl(article.url),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                        child: Stack(
                          children: [
                            // Фоновое изображение - ИСПРАВЛЕННЫЙ КОД
                            _buildFeaturedImage(article.imageUrl),

                            // Градиент и текст
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.8),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      article.source,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      article.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time, size: 12, color: Colors.white70),
                                        const SizedBox(width: 4),
                                        Text(
                                          _formatTimeAgo(article.publishedAt),
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Индикатор страниц
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _featuredArticles.length,
                        (index) => Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == index
                            ? Colors.white
                            : Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildFeaturedImage(String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: Colors.grey[200],
        child: Image.network(
          imageUrl,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[200],
              child: const Center(
                child: Icon(
                  Icons.article,
                  size: 50,
                  color: Colors.grey,
                ),
              ),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNewsList() {
    final filteredArticles = _selectedCategory == 'Все'
        ? _articles
        : _articles.where((article) => article.category == _selectedCategory).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text(
                'Все новости (${filteredArticles.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                'Обновлено: ${_formatTimeAgo(DateTime.now())}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),

        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: filteredArticles.length,
          itemBuilder: (context, index) {
            final article = filteredArticles[index];
            return _buildNewsCard(article);
          },
        ),
      ],
    );
  }

  Widget _buildNewsCard(NewsArticle article) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () => _launchUrl(article.url),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Изображение
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    article.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(
                            Icons.article,
                            size: 30,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Контент
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Категория
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(article.category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        article.category,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: _getCategoryColor(article.category),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Заголовок
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    // Описание
                    Text(
                      article.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 12),

                    // Информация внизу
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                article.source,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                _formatTimeAgo(article.publishedAt),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Читать',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildShimmerLoader() {
    return Column(
      children: List.generate(3, (index) => _buildShimmerItem()),
    );
  }

  Widget _buildShimmerItem() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        // Removed Shimmer.fromColors and replaced with static grey containers
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey[300], // Static grey placeholder
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 80,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.grey[300], // Static grey placeholder
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Colors.grey[300], // Static grey placeholder
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Colors.grey[300], // Static grey placeholder
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          width: 60,
                          height: 12,
                          color: Colors.grey[300], // Static grey placeholder
                        ),
                      ),
                      Container(
                        width: 60,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.grey[300], // Static grey placeholder
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    final colors = {
      'Технологии': Colors.blue,
      'Политика': Colors.red,
      'Спорт': Colors.green,
      'Экономика': Colors.orange,
      'Наука': Colors.purple,
    };
    return colors[category] ?? Colors.grey;
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} мин назад';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} ч назад';
    } else {
      return '${difference.inDays} дн назад';
    }
  }
}
