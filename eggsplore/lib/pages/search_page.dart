import 'package:flutter/material.dart';
import 'package:eggsplore/pages/product_result_page.dart';
import 'package:eggsplore/pages/shop_result_page.dart';
import 'package:eggsplore/widget/TopNavBar.dart';
import 'package:eggsplore/pages/chat_page.dart';
import 'package:eggsplore/constants/colors.dart';

class SearchPage extends StatelessWidget {
  final String query;

  const SearchPage({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.ink),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: TopNavBar(
                        showCart: false,
                        initialQuery: query,
                        onChatTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ChatPage(),
                            ),
                          );
                        },
                        onSearch: (value) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SearchPage(query: value),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: const TabBar(
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  labelColor: AppColors.ink,
                  unselectedLabelColor: AppColors.muted,
                  tabs: [
                    Tab(text: "Produk"),
                    Tab(text: "Toko"),
                  ],
                ),
              ),

              Expanded(
                child: TabBarView(
                  children: [
                    ProductResultPage(query: query),
                    ShopResultPage(query: query),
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
