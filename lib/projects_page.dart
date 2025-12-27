import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:materialize_app/project_detail_page.dart';
import 'add_project_page.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  // LIST OF PROJECT MODELS
  List<Map<String, dynamic>> projects = [];

  // void addNewProject(Map<String, dynamic> project) {
  //   setState(() {
  //     projects.insert(0, project);
  //   });
  // }

  @override
  void initState() {
    super.initState();
    fetchProjects();
  }

  Future<void> fetchProjects() async {
    try {
      final response = await http.get(
        Uri.parse(
            "https://app.conceptionsindia.in/api/get_projects.php?action=list"),
      );
      debugPrint("PROJECT LIST RESPONSE: ${response.body}");

      final data = jsonDecode(response.body);
      if (data["success"] == true) {
        setState(() {
          projects = List<Map<String, dynamic>>.from(data["projects"]);
        });
      }
    } catch (e) {
      debugPrint("FETCH PROJECT ERROR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1214),
        elevation: 0,
        title: const Text("Projects", style: TextStyle(color: Colors.white)),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A1F22),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProjectPage()),
          );

          if (result != null) {
            fetchProjects();
          }
        },
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: projects.isEmpty
          ? const Center(
              child: Text(
                "No projects added yet",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final p = projects[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectDetailPage(
                          projectId: p["projectId"],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF162325),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        // LEFT SIDE - TEXT
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p["projectName"] ?? "Unnamed Project",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "${p["clientName"]} | ${p["date"]}",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Designer: ${p["designer"]} ",
                                style: const TextStyle(color: Colors.white54),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),
                        // RIGHT SIDE - IMAGE
                        // ClipRRect(
                        //   borderRadius: BorderRadius.circular(12),
                        //   child: Image.asset(
                        //     "assets/images/project1.jpg",
                        //     width: 70,
                        //     height: 70,
                        //     fit: BoxFit.cover,
                        //   ),
                        // ),

                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                "assets/images/project1.jpg",
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                              ),
                            ),

                            // VERSION BADGE
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "V${p["latestVersion"] ?? 1}",
                                  // ignore: prefer_const_constructors
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
