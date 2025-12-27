import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'models/project_model.dart';
import 'floors_page.dart';

class ProjectDetailPage extends StatefulWidget {
  final int projectId;

  const ProjectDetailPage({
    super.key,
    required this.projectId,
  });

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  Map<String, dynamic>? versionData;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchLatestVersion();
  }

  Future<void> fetchLatestVersion() async {
    try {
      final response = await http.get(
        Uri.parse(
          "https://app.conceptionsindia.in/api/get_projects.php?action=latest&project_id=${widget.projectId}",
        ),
      );
      debugPrint("RAW LATEST VERSION RESPONSE: ${response.body}");
      final data = jsonDecode(response.body);
      if (data["success"] == true) {
        setState(() {
          versionData = data;
          loading = false;
        });
      } else {
        loading = false;
      }
    } catch (e) {
      loading = false;
      debugPrint("FETCH LATEST VERSION ERROR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Project Details"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : versionData == null
              ? const Center(child: Text("No data found"))
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final List revisions =
        List<Map<String, dynamic>>.from(versionData!["revisions"]);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: revisions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final v = revisions[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            debugPrint('Something will do here');
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (_) => FloorsPage(
            //       project: widget.project, // 👈 REQUIRED
            //       projectId: widget.projectId, // 👈 REQUIRED
            //       versionId: v["versionId"],
            //       isEdit: true,
            //     ),
            //   ),
            // );
          },
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF162325),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F1214),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.image_outlined,
                        size: 42,
                        color: Colors.white24,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Version: V${v["versionNo"]}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Designer: ${v["designerName"]}",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        "Updated: ${v["createdAt"].toString().split(" ").first}",
                        style: const TextStyle(color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
