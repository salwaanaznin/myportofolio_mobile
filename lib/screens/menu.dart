import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';
import 'package:provider/provider.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;

    final List<ItemHomepage> items = [
      ItemHomepage(
        'Lihat Projects',
        Icons.folder_outlined,
        const Color(0xFFC5B4E3),
      ),
      ItemHomepage(
        'Tambah Proyek',
        Icons.add_box_outlined,
        const Color(0xFFD8B4E2),
      ),
      ItemHomepage(
        'Lihat Education',
        Icons.school_outlined,
        const Color(0xFFE9B8D0),
      ),
      ItemHomepage(
        'Tambah Education',
        Icons.add_circle_outline,
        const Color(0xFFF1C6D8),
      ),
      ItemHomepage(
        isLoggedIn ? 'Logout' : 'Login',
        isLoggedIn ? Icons.logout : Icons.login,
        const Color(0xFFB8A4D4),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MyPortfolio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      drawer: const LeftDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to MyPortfolio!',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Explore and manage your personal portfolio.'),
            const SizedBox(height: 24),
            GridView.count(
              primary: false,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [for (var item in items) ItemCard(item)],
            ),
          ],
        ),
      ),
    );
  }
}

class ItemHomepage {
  final String name;
  final IconData icon;
  final Color color;

  ItemHomepage(this.name, this.icon, this.color);
}
