import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'MyPortfolio',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Personal Portfolio',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),

          // Home
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const MyHomePage()),
                (route) => false,
              );
            },
          ),

          // Public Project List
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('View Projects'),
            onTap: () {
              final navigator = Navigator.of(context);
              navigator.pop();

              navigator.push(
                MaterialPageRoute(
                  builder: (context) => const ProjectListScreen(),
                ),
              );
            },
          ),

          // Authenticated Project Form
          ListTile(
            leading: const Icon(Icons.add_box_outlined),
            title: const Text('Add Project'),
            onTap: () async {
              final loggedIn = await ensureLoggedIn(context);

              if (!context.mounted || !loggedIn) return;

              final navigator = Navigator.of(context);
              navigator.pop();

              navigator.push(
                MaterialPageRoute(
                  builder: (context) => const ProjectFormPage(),
                ),
              );
            },
          ),

          const Divider(),

          // Assignment 9: Public Education List
          ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('View Education'),
            onTap: () {
              final navigator = Navigator.of(context);
              navigator.pop();

              navigator.push(
                MaterialPageRoute(
                  builder: (context) => const EducationListScreen(),
                ),
              );
            },
          ),

          // Assignment 9: Authenticated Education Form
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Education'),
            onTap: () async {
              final loggedIn = await ensureLoggedIn(context);

              if (!context.mounted || !loggedIn) return;

              final navigator = Navigator.of(context);
              navigator.pop();

              final saved = await navigator.push<bool>(
                MaterialPageRoute(
                  builder: (context) => const EducationFormPage(),
                ),
              );

              if (!navigator.mounted) return;

              if (saved == true) {
                navigator.push(
                  MaterialPageRoute(
                    builder: (context) => const EducationListScreen(),
                  ),
                );
              }
            },
          ),

          const Divider(),

          // Reactive Login / Logout
          ListTile(
            leading: Icon(isLoggedIn ? Icons.logout : Icons.login),
            title: Text(isLoggedIn ? 'Logout' : 'Login'),
            onTap: () async {
              if (isLoggedIn) {
                await context.read<AuthState>().logout();

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logout successful.')),
                );

                Navigator.pop(context);
              } else {
                final loggedIn = await ensureLoggedIn(context);

                if (!context.mounted) return;

                if (loggedIn) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Login successful.')),
                  );

                  Navigator.pop(context);
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
