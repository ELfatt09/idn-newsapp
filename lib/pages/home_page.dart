import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../controllers/news_controller.dart';
import '../controllers/theme_controller.dart';
import '../widgets/news_card.dart';
import '../widgets/category_chips.dart';
import 'search_page.dart';
import 'favorites_page.dart';
import '../pages/detail_page.dart';

class HomePage extends StatelessWidget {
  final NewsController newsController = Get.put(NewsController());
  final ThemeController themeController = Get.find<ThemeController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Custom Header (ganti AppBar)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.search),
                    onPressed: () => Get.to(() => SearchPage()),
                  ),
                  Row(
                    children: [
                      Icon(Icons.sunny, color: Colors.orange, size: 20),
                      SizedBox(width: 6),
                      Text(
                        "55°F",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.favorite),
                        onPressed: () => Get.to(() => FavoritesPage()),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'theme') {
                            themeController.toggleTheme();
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'theme',
                            child: Row(
                              children: [
                                Icon(
                                  themeController.isDarkMode.value
                                      ? Icons.light_mode
                                      : Icons.dark_mode,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  themeController.isDarkMode.value
                                      ? 'Mode Terang'
                                      : 'Mode Gelap',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ✅ Breaking News Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Breaking News",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Tuesday, 28 February",
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),

            // ✅ Breaking News Card (ambil artikel pertama)
            Obx(() {
              if (newsController.articles.isEmpty) return SizedBox();

              final articles = newsController.articles.take(3).toList();

              return CarouselSlider(
                items: articles.map((article) {
                  return GestureDetector(
                    onTap: () => Get.to(() => DetailPage(article: article)),
                    child: Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        image: DecorationImage(
                          image: NetworkImage(article.urlToImage ?? ''),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            Colors.black.withOpacity(0.3),
                            BlendMode.darken,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Text(
                            article.title,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(color: Colors.black54, blurRadius: 4),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
                options: CarouselOptions(
                  height: 200,
                  aspectRatio: 16 / 9,
                  viewportFraction: 0.8,
                  initialPage: 0,
                  enableInfiniteScroll: true,
                  autoPlay: true,
                  autoPlayInterval: Duration(seconds: 3),
                  autoPlayAnimationDuration: Duration(milliseconds: 800),
                  autoPlayCurve: Curves.fastOutSlowIn,
                ),
              );
            }),

            // ✅ Category Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: CategoryChips(),
            ),

            // ✅ News Feed
            Expanded(
              child: Obx(() {
                if (newsController.isLoading.value) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Memuat berita...'),
                      ],
                    ),
                  );
                }

                if (newsController.errorMessage.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.black,
                          ),
                          SizedBox(height: 16),
                          Text(
                            newsController.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => newsController.refreshNews(),
                            child: Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (newsController.articles.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.article_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Tidak ada berita tersedia',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                // ✅ List berita dimulai dari index 1 (karena index 0 dipakai Breaking News)
                return RefreshIndicator(
                  onRefresh: () async {
                    newsController.refreshNews();
                  },
                  child: ListView.builder(
                    padding: EdgeInsets.all(8),
                    itemCount: newsController.articles.length - 1,
                    itemBuilder: (context, index) {
                      return NewsCard(
                        article: newsController.articles[index + 1],
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
