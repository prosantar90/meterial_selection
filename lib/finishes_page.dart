import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:materialize_app/models/project_model.dart';
import 'package:materialize_app/utils/navigation_helper.dart';
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
// ignore: unused_import
import 'package:materialize_app/thank_you_page.dart';

class FinishOption {
  TextEditingController furnitureCtrl;
  TextEditingController typeCtrl;
  TextEditingController brandCtrl;
  TextEditingController folderCtrl;
  TextEditingController codeCtrl;
  TextEditingController pageCtrl;
  TextEditingController edgeBrandCtrl;
  TextEditingController edgeCodeCtrl;
  TextEditingController purposeCtrl;
  TextEditingController remarksCtrl;
  File? photo;
  String? selectedType;

  FinishOption({
    TextEditingController? furnitureCtrl,
    TextEditingController? typeCtrl,
    TextEditingController? brandCtrl,
    TextEditingController? folderCtrl,
    TextEditingController? codeCtrl,
    TextEditingController? pageCtrl,
    TextEditingController? edgeBrandCtrl,
    TextEditingController? edgeCodeCtrl,
    final TextEditingController? purposeCtrl,
    TextEditingController? remarksCtrl,
    this.photo,
    this.selectedType,
  })  : furnitureCtrl = furnitureCtrl ?? TextEditingController(),
        typeCtrl = typeCtrl ?? TextEditingController(),
        brandCtrl = brandCtrl ?? TextEditingController(),
        folderCtrl = folderCtrl ?? TextEditingController(),
        codeCtrl = codeCtrl ?? TextEditingController(),
        pageCtrl = pageCtrl ?? TextEditingController(),
        edgeBrandCtrl = edgeBrandCtrl ?? TextEditingController(),
        edgeCodeCtrl = edgeCodeCtrl ?? TextEditingController(),
        purposeCtrl = purposeCtrl ?? TextEditingController(),
        remarksCtrl = remarksCtrl ?? TextEditingController();

  FinishOption duplicate() {
    return FinishOption(
      furnitureCtrl: TextEditingController(text: furnitureCtrl.text),
      typeCtrl: TextEditingController(text: typeCtrl.text),
      brandCtrl: TextEditingController(text: brandCtrl.text),
      folderCtrl: TextEditingController(text: folderCtrl.text),
      codeCtrl: TextEditingController(text: codeCtrl.text),
      pageCtrl: TextEditingController(text: pageCtrl.text),
      edgeBrandCtrl: TextEditingController(text: edgeBrandCtrl.text),
      edgeCodeCtrl: TextEditingController(text: edgeCodeCtrl.text),
      purposeCtrl: TextEditingController(text: purposeCtrl.text),
      remarksCtrl: TextEditingController(text: remarksCtrl.text),
      photo: photo != null ? File(photo!.path) : null,
      selectedType: selectedType,
    );
  }

  void dispose() {
    furnitureCtrl.dispose();
    typeCtrl.dispose();
    brandCtrl.dispose();
    folderCtrl.dispose();
    codeCtrl.dispose();
    pageCtrl.dispose();
    edgeBrandCtrl.dispose();
    edgeCodeCtrl.dispose();
    purposeCtrl.dispose();
    remarksCtrl.dispose();
  }
}

class FinishesPage extends StatefulWidget {
  final ProjectModel project;
  final int startFloorIndex; // zero-based
  final int startRoomIndex; // zero-based

  const FinishesPage({
    super.key,
    required this.project,
    this.startFloorIndex = 0,
    this.startRoomIndex = 0,
    required String floorName,
    required String roomName,
  });
  @override
  State<FinishesPage> createState() => _FinishesPageState();
}

class _FinishesPageState extends State<FinishesPage> {
  final List<String> finishTypes = [
    'Type A',
    'Type B',
    'Laminate',
    'Veneer',
    'Solid Wood',
  ];

  final List<FinishOption> finishOptions = [];
  final ImagePicker picker = ImagePicker();

  // track which floor/room we're currently adding finishes for
  late int currentFloorIndex;
  late int currentRoomIndex;

  // collected finishes keyed by "floor:room" -> list of finishes
  final Map<String, List<Map<String, dynamic>>> collected = {};

  @override
  void initState() {
    super.initState();
    currentFloorIndex = widget.startFloorIndex;
    currentRoomIndex = widget.startRoomIndex;
    // start with one blank finish option
    finishOptions.add(FinishOption());
  }

  // --- Helpers to read project floors/rooms safely ---
  int _floorCount() {
    try {
      final f = widget.project.floors;
      return f.length;
    } catch (_) {}
    return 0;
  }

  int _roomCount(int floorIdx) {
    try {
      final floor = widget.project.floors[floorIdx];
      final rooms = floor.rooms;
      return rooms.length;
    } catch (_) {}
    return 0;
  }

  String _floorName(int floorIdx) {
    try {
      final floor = widget.project.floors[floorIdx];
      return floor.title.toString();
    } catch (_) {}
    return "Floor ${floorIdx + 1}";
  }

  String _roomName(int floorIdx, int roomIdx) {
    try {
      final name = widget.project.floors[floorIdx].rooms[roomIdx].name;
      return name.toString();
    } catch (_) {}
    return "Room ${roomIdx + 1}";
  }

  // image picker per option
  Future<void> pickFromCameraFor(FinishOption option) async {
    final XFile? img = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      maxHeight: 400,
    );

    if (img != null) {
      setState(() {
        option.photo = File(img.path);
      });
    }
  }

// File pic
  Future<void> pickFromFilesFor(option) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'svg'],
      );

      if (result != null && result.files.isNotEmpty) {
        final path = result.files.single.path;
        if (path != null) {
          setState(() {
            option.photo = File(path);
          });
        }
      }
    } catch (e) {
      debugPrint("FILE PICK ERROR: $e");
    }
  }

// this for image cmprassing
  Future<String?> compressAndBase64(File file) async {
    // ❌ Web / Desktop / unsupported

    try {
      final compressed = await FlutterImageCompress.compressWithFile(
        file.absolute.path,
        quality: 70,
        minWidth: 1024,
        minHeight: 768,
      );
      if (compressed == null) return null;
      return base64Encode(compressed);
    } catch (e) {
      // fallback if platform doesn't support compression
      final bytes = await file.readAsBytes();
      return base64Encode(bytes);
    }
  }

// this is post data to server through php code
  Future<bool> submitProject(Map<String, dynamic> payload) async {
    try {
      final url =
          Uri.parse("https://app.conceptionsindia.in/api/save_project.php");
      final re = await http.post(
        url,
        headers: {
          "Content-type": "application/json",
        },
        body: jsonEncode(payload),
      );
      debugPrint("STATUS CODE: ${re.statusCode}");
      debugPrint("RAW RESPONSE: ${re.body}");

      if (re.statusCode == 200) {
        final res = jsonDecode(re.body);
        return res['success'] == true;
      } else {
        debugPrint("https error: ${re.statusCode}");
        return false;
      }
    } catch (e) {
      debugPrint('Api Error - $e');
      return false;
    }
  }

// This is for dropDown widget
  Widget buildDropdown(
    String label,
    TextEditingController controller,
    List<String> items, {
    bool showBorder = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF152528),
            borderRadius: BorderRadius.circular(12),
            border: showBorder ? Border.all(color: Colors.white24) : null,
          ),
          child: DropdownButtonFormField<String>(
            value: controller.text.isNotEmpty ? controller.text : null,
            items: items
                .map(
                  (s) => DropdownMenuItem(
                    value: s,
                    child: Text(s, style: const TextStyle(color: Colors.white)),
                  ),
                )
                .toList(),
            onChanged: (v) {
              setState(() {
                controller.text = v ?? '';
              });
            },
            dropdownColor: const Color(0xFF152528),
            decoration: const InputDecoration(border: InputBorder.none),
            style: const TextStyle(color: Colors.white),
            isExpanded: true,
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget buildInput(
    String label,
    TextEditingController controller,
    String hint, {
    bool showBorder = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF152528),
            borderRadius: BorderRadius.circular(12),
            border: showBorder ? Border.all(color: Colors.white24) : null,
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white38),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget buildFinishOption(FinishOption option, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                "Finish Option ${index + 1}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (index != 0)
              IconButton(
                onPressed: () {
                  setState(() {
                    option.dispose();
                    finishOptions.removeAt(index);
                  });
                },
                icon: const Icon(Icons.delete, color: Colors.redAccent),
              ),
          ],
        ),
        const SizedBox(height: 10),

        // PHOTO preview
        const Text(
          "Photo",
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 8),

        GestureDetector(
          onTap: () => pickFromFilesFor(option),
          child: Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF2C2F33),
                borderRadius: BorderRadius.circular(12),
              ),
              child: option.photo == null
                  ? const Center(
                      child: Text(
                        'Click to upload\nor use camera\nSVG, PNG, JPG (MAX. 800x400px)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white60),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(option.photo!, fit: BoxFit.cover))),
        ),

        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => pickFromCameraFor(option),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFF1F2426),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt, color: Colors.white),
                SizedBox(width: 10),
                Text("Access Camera", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Furniture name
        buildInput(
          "Furniture Name",
          option.furnitureCtrl,
          "e.g., Wardrobe",
          showBorder: true,
        ),
        buildInput(
          "Selected For",
          option.purposeCtrl,
          "Selected For",
          showBorder: true,
        ),

        // Type dropdown
        buildDropdown("Type", option.typeCtrl, finishTypes, showBorder: true),

        // Brand + Folder
        Row(
          children: [
            Expanded(
              child: buildInput(
                "Brand",
                option.brandCtrl,
                "Brand name",
                showBorder: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: buildInput(
                "Folder/Book Name",
                option.folderCtrl,
                "Folder name",
                showBorder: true,
              ),
            ),
          ],
        ),

        // Code + Page
        Row(
          children: [
            Expanded(
              child: buildInput(
                "Code",
                option.codeCtrl,
                "Finish code",
                showBorder: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: buildInput(
                "Page Number",
                option.pageCtrl,
                "Page number",
                showBorder: true,
              ),
            ),
          ],
        ),

        // EdgeBrand + EdgeCode
        Row(
          children: [
            Expanded(
              child: buildInput(
                "EdgeBand Brand",
                option.edgeBrandCtrl,
                "Brand name",
                showBorder: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: buildInput(
                "EdgeBand Code",
                option.edgeCodeCtrl,
                "Edge band code",
                showBorder: true,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        const Text("Remarks", style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF152528),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: TextField(
            controller: option.remarksCtrl,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: "Add any notes...",
              hintStyle: TextStyle(color: Colors.white38),
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  // Save finishes for current room and move to next room/floor or finish flow
  // void saveFinish() {
  //   final List<Map<String, dynamic>> finishes = finishOptions.map((o) {
  //     return {
  //       "furniture": o.furnitureCtrl.text,
  //       "photo": o.photo?.path ?? "",
  //       "type": o.typeCtrl.text,
  //       "brand": o.brandCtrl.text,
  //       "folder": o.folderCtrl.text,
  //       "code": o.codeCtrl.text,
  //       "page": o.pageCtrl.text,
  //       "edgeBrand": o.edgeBrandCtrl.text,
  //       "edgeCode": o.edgeCodeCtrl.text,
  //       "selectedFor": o.purposeCtrl.text,
  //       "remarks": o.remarksCtrl.text,
  //     };
  //   }).toList();
  //   final key = "$currentFloorIndex:$currentRoomIndex";
  //   collected[key] = finishes;
  //   // determine next indices
  //   final int floors = _floorCount();
  //   final int roomsInThisFloor = _roomCount(currentFloorIndex);

  //   bool moved = false;
  //   if (currentRoomIndex + 1 < roomsInThisFloor) {
  //     // move to next room on same floor
  //     setState(() {
  //       currentRoomIndex += 1;
  //       _resetFinishOptions();
  //     });
  //     moved = true;
  //   } else if (currentFloorIndex + 1 < floors) {
  //     // move to next floor's first room
  //     setState(() {
  //       currentFloorIndex += 1;
  //       currentRoomIndex = 0;
  //       _resetFinishOptions();
  //     });
  //     moved = true;
  //   }
  //   if (moved) {
  //     final nextFloor = _floorName(currentFloorIndex);
  //     final nextRoom = _roomName(currentFloorIndex, currentRoomIndex);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text('Saved. Moving to $nextFloor - $nextRoom'),
  //         duration: const Duration(seconds: 2),
  //       ),
  //     );
  //     // keep user on same page (now showing next room)
  //     return;
  //   }
  //   // final payload = widget.project.toJson() as Map<String, dynamic>;
  //   final Map<String, dynamic> payload = widget.project.toJson();

  //   payload["collectedFinishes"] = collected;

  //   // print("======= FINAL PROJECT PAYLOAD =======");
  //   // print(const JsonEncoder.withIndent("  ").convert(payload));
  //   // print("=====================================");

  //   Navigator.pop(context, payload);

  //   // THEN move to Thank You Page (after return)
  //   // Optionally generate and share PDF
  //   _generatePdfAndShare(payload);
  //   Navigator.pushReplacement(
  //     context,
  //     MaterialPageRoute(builder: (_) => ThankYouPage(projectData: payload)),
  //   );
  // }

  Future<void> saveFinish() async {
    final finishes = finishOptions.map((o) {
      return {
        "furniture": o.furnitureCtrl.text,
        // "photo": o.photo != null ? compressAndBase64(o.photo!) : null,
        "type": o.typeCtrl.text,
        "brand": o.brandCtrl.text,
        "folder": o.folderCtrl.text,
        "code": o.codeCtrl.text,
        "page": o.pageCtrl.text,
        "edgeBrand": o.edgeBrandCtrl.text,
        "edgeCode": o.edgeCodeCtrl.text,
        "selectedFor": o.purposeCtrl.text,
        "remarks": o.remarksCtrl.text,
      };
    }).toList();

    collected["$currentFloorIndex:$currentRoomIndex"] = finishes;

    if (currentRoomIndex + 1 < _roomCount(currentFloorIndex)) {
      setState(() {
        currentRoomIndex++;
        _resetFinishOptions();
      });
      return;
    }

    if (currentFloorIndex + 1 < _floorCount()) {
      setState(() {
        currentFloorIndex++;
        currentRoomIndex = 0;
        _resetFinishOptions();
      });
      return;
    }
    final payload = widget.project.toJson();
    payload["collectedFinishes"] = collected;
    // 🔥 DEBUG – PRINT FULL PAYLOAD
    debugPrint("========== FINAL PAYLOAD ==========");
    debugPrint(jsonEncode(payload));
    debugPrint("===================================");

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final success = await submitProject(payload);
    if (!mounted) return;
    Navigator.pop(context); // close loader
    if (success) {
      await _generatePdfAndShare(payload);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ThankYouPage(projectData: payload),
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to save project"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _resetFinishOptions() {
    // dispose existing controllers for current options
    for (final o in finishOptions) {
      o.dispose();
    }
    finishOptions.clear();
    finishOptions.add(FinishOption());
  }

  @override
  void dispose() {
    for (final o in finishOptions) {
      o.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final floorName = _floorName(currentFloorIndex);
    final roomName = _roomName(currentFloorIndex, currentRoomIndex);
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // HEADER
              Center(
                child: Column(
                  children: [
                    IconButton(
                      onPressed: () => goHome(context),
                      icon: const Icon(
                        Icons.home,
                        size: 50,
                        color: Color(0xFFCBA892),
                      ),
                    ),

                    // const Icon(Icons.home, color: Color(0xFFCBA892), size: 50),

                    const SizedBox(height: 8),
                    const Text(
                      "Conceptions India",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        "$floorName${floorName.isNotEmpty && roomName.isNotEmpty ? ' - ' : ''}$roomName",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // render each finish option inside a card
              for (int i = 0; i < finishOptions.length; i++) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF152528),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: buildFinishOption(finishOptions[i], i),
                ),
              ],

              // ADD MORE FINISHES BUTTON (appends another finish option below the form)
              GestureDetector(
                onTap: () {
                  setState(() {
                    finishOptions.add(FinishOption());
                  });
                },
                child: Container(
                  height: 50,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F2426),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Center(
                    child: Text(
                      "+ Add more finishes",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                ),
              ),

              // Duplicate finishes FINISHES BUTTON (Duplicate another finish option below the form with user input data)
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  debugPrint(finishOptions.last.furnitureCtrl.text);
                  if (finishOptions.isEmpty) return;
                  setState(() {
                    final copiedFinish = finishOptions.last.duplicate();
                    finishOptions.add(copiedFinish);
                  });
                },
                child: Container(
                  height: 50,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F2426),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Center(
                    child: Row(
                      mainAxisSize: MainAxisSize
                          .min, // Keeps the icon and text centered together
                      children: [
                        Icon(
                          Icons.copy, // The "copy" icon
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(
                            width:
                                8), // Adds space between the icon and the text
                        Text(
                          "Duplicate Finishes",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // SUBMIT BUTTON (Save finishes for current room, then auto-move to next room/floor or finish)
              GestureDetector(
                onTap: saveFinish,
                child: Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF26C6F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      // change label depending on whether more rooms remain
                      (currentRoomIndex + 1 < _roomCount(currentFloorIndex) ||
                              currentFloorIndex + 1 < _floorCount())
                          ? "Save and Continue"
                          : "Save and Finish",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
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

  Future<Uint8List> _buildPdfBytes(Map<String, dynamic> payload) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        build: (context) {
          final List<pw.Widget> items = [
            pw.Header(
              level: 0,
              child: pw.Text(
                payload['project_title'] ?? 'Project',
                style: const pw.TextStyle(fontSize: 24),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text('Floor/Room mapping:'),
            pw.SizedBox(height: 6),
          ];
          // add collectedFinishes summary if present
          final collected =
              payload['collectedFinishes'] as Map<String, dynamic>? ?? {};
          collected.forEach((key, finishList) {
            items.add(
              pw.Text(
                '== $key ==',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            );
            for (final f in (finishList as List)) {
              items.add(
                pw.Bullet(
                  text:
                      'Furniture: ${f['furniture'] ?? ''} | Type: ${f['type'] ?? ''}',
                ),
              );
            }
            items.add(pw.SizedBox(height: 6));
          });
          return items;
        },
      ),
    );
    return pdf.save();
  }

  Future<void> _generatePdfAndShare(Map<String, dynamic> payload) async {
    final bytes = await _buildPdfBytes(payload);
    // open share/print sheet
    await Printing.sharePdf(
      bytes: bytes,
      filename: '${payload['project_title'] ?? 'project'}.pdf',
    );
  }
}
