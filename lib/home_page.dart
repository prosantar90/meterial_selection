import 'package:flutter/material.dart';
import 'settings_page.dart';
import 'projects_page.dart';
import 'profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      bottomNavigationBar: const _BottomNavBar(),
      // floatingActionButtonLocation: FloatingActionButtonLocation.endContained,
      // floatingActionButton: FloatingActionButton(
      //   backgroundColor: const Color(0xFF1A1F22),
      //   onPressed: () {},
      //   child: const Icon(Icons.add, size: 28, color: Colors.white),
      // ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ListView(
            children: [
              const SizedBox(height: 15),

              // Header (icon + text)
              const Row(
                children: [
                  Icon(Icons.home, color: Color(0xFFCBA892), size: 30),
                  SizedBox(width: 10),
                  Text(
                    "Conceptions India",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // Recent Projects Title Row
              _sectionHeader("Recent Projects"),

              const SizedBox(height: 12),

              // Horizontal scroll of project cards
              SizedBox(
                height: 260,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    ProjectCard(
                      imagePath: "assets/images/project1.jpg",
                      title: "Kensington Residence",
                      client: "The Smiths",
                    ),
                    SizedBox(width: 20),
                    ProjectCard(
                      imagePath: "assets/images/project2.jpg",
                      title: "Downtown Loft",
                      client: "James Carter",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              _sectionHeader("Material Library"),

              const SizedBox(height: 12),

              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LibraryCard(
                    icon: Icons.layers_outlined,
                    title: "Browse Materials",
                  ),
                  LibraryCard(
                    icon: Icons.style_outlined,
                    title: "Add New Sample",
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Section title + View All
  Widget _sectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          "View All",
          style: TextStyle(color: Color(0xFFCBA892), fontSize: 14),
        ),
      ],
    );
  }
}

// ---------------------------
// Project card widget
// ---------------------------
class ProjectCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final String client;

  const ProjectCard({
    super.key,
    required this.imagePath,
    required this.title,
    required this.client,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: const Color(0xFF162325),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            child: Image.asset(
              imagePath,
              height: 150,
              width: 220,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Client: $client",
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------
// Material Library Card
// ---------------------------
class LibraryCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const LibraryCard({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 155,
      height: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF162325),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFCBA892), size: 40),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ---------------------------
// Bottom Navigation Bar
// ---------------------------
class _BottomNavBar extends StatefulWidget {
  const _BottomNavBar();

  @override
  State<_BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<_BottomNavBar> {
  int selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() => selectedIndex = index);

    if (index == 3) {
      // SETTINGS page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SettingsPage()),
      );
    }

    if (index == 2) {
      // PROFILE page (optional)
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    }
    if (index == 1) {
      // Projects page (optional)
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProjectsPage()),
      );
    }

    // index 0 = Home, 1 = Projects — no screens yet
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: const Color(0xFF162325),
      selectedItemColor: const Color(0xFFCBA892),
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,
      currentIndex: selectedIndex,
      onTap: _onItemTapped,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Projects"),
        BottomNavigationBarItem(
          icon: Icon(Icons.library_books),
          label: "Library",
        ),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
      ],
    );
  }
}
