import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:materialize_app/utils/navigation_helper.dart';
import 'models/project_model.dart';
import 'floors_page.dart';

class AddProjectPage extends StatefulWidget {
  const AddProjectPage({super.key});

  @override
  State<AddProjectPage> createState() => _AddProjectPageState();
}

class _AddProjectPageState extends State<AddProjectPage> {
  DateTime selectedDate = DateTime.now();

  final clientCtrl = TextEditingController();
  final projectCtrl = TextEditingController();
  final projectIdCtrl = TextEditingController();
  final designerCtrl = TextEditingController();

  final TextEditingController dateController = TextEditingController();
  final DateFormat formatter = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    dateController.text = formatter.format(selectedDate);
  }

  /// DATE PICKER
  Future<void> pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
        dateController.text = formatter.format(date);
      });
    }
  }

  /// MAIN SUBMIT FUNCTION
  Future<void> submitProject() async {
    if (clientCtrl.text.isEmpty ||
        projectCtrl.text.isEmpty ||
        projectIdCtrl.text.isEmpty ||
        designerCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Fill all fields")));
      return;
    }

    /// Create the initial ProjectModel (Step 1)
    final project = ProjectModel(
      date: dateController.text,
      clientName: clientCtrl.text,
      projectName: projectCtrl.text,
      projectId: projectIdCtrl.text,
      designer: designerCtrl.text,
      floors: [], // will be filled on next page
    );

    /// Move to FLOORS PAGE (Step 2)
    final updatedProject = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FloorsPage(project: project)),
    );

    /// Only return if user pressed SAVE on Floors Page
    // if (updatedProject != null && updatedProject is ProjectModel) {
    //   // ignore: use_build_context_synchronously
    //   Navigator.pop(context, updatedProject);
    // }

    if (updatedProject != null) {
      // ignore: use_build_context_synchronously
      Navigator.pop(context, updatedProject);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),

              /// HEADER
              Center(
                child: Column(
                  children: [
                    IconButton(onPressed: () => goHome(context),
                        icon: const Icon(
                          Icons.home,
                          size:50,
                          color: Color(0xFFCBA892),
                        ),
                    ),

                    
                    const SizedBox(height: 8),
                    const Text(
                      "Conceptions India",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              /// DATE FIELD
              const Text("Date", style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),

              GestureDetector(
                onTap: pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF152528),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateController.text,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const Icon(Icons.calendar_today, color: Colors.white70),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),
              buildInput("Client Name", clientCtrl),
              buildInput("Project Name", projectCtrl),
              buildInput("Project ID", projectIdCtrl),
              buildInput("Lead Designer", designerCtrl),

              const SizedBox(height: 40),

              /// SUBMIT BUTTON
              GestureDetector(
                onTap: submitProject,
                child: Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF26C6F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      "Add Project",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// INPUT BUILDER
  Widget buildInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF152528),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              hintStyle: TextStyle(color: Colors.white38),
            ),
          ),
        ),
        const SizedBox(height: 25),
      ],
    );
  }
}
