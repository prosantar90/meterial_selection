// import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart' as pdf;
import 'package:printing/printing.dart';
import 'projects_page.dart';

class ThankYouPage extends StatelessWidget {
  final Map<String, dynamic> projectData;

  const ThankYouPage({super.key, required this.projectData});

  // build PDF bytes from payload (expects payload['collectedFinishes'] as Map<String, dynamic>)

  // Helper function to convert the index key (e.g., '0:0') to a friendly name
  String getFriendlyNameFromKey(String key, Map<String, dynamic> payload) {
    try {
      // 1. Split the key (e.g., '0:0' -> ['0', '0'])
      final parts = key.split(':');
      final floorIndex = int.parse(parts[0]);
      final roomIndex = int.parse(parts[1]);

      // 2. Access the 'floors' list
      final floors = payload['floors'] as List<dynamic>;

      // 3. Access the specific floor map
      final floorMap = floors[floorIndex] as Map<String, dynamic>;
      final floorTitle = floorMap['title']?.toString() ?? 'Unknown Floor';

      // 4. Access the specific room map
      final rooms = floorMap['rooms'] as List<dynamic>;
      final roomMap = rooms[roomIndex] as Map<String, dynamic>;
      final roomName = roomMap['name']?.toString() ?? 'Unknown Room';

      return '$floorTitle - $roomName';
    } catch (e) {
      // Return the original key if any parsing or indexing fails (safety)
      debugPrint('Error parsing key $key: $e');
      return key;
    }
  }

  Future<Uint8List> _buildPdfBytes(Map<String, dynamic> payload) async {
    // preload images
    final Map<String, Uint8List> imageCache = {};
    for (final entry
        in ((payload['collectedFinishes'] as Map<String, dynamic>?) ?? {})
            .entries) {
      for (final f in (entry.value as List)) {
        final photoPath = (f['photo'] ?? '').toString();
        if (photoPath.isNotEmpty) {
          try {
            final file = File(photoPath);
            if (await file.exists()) {
              imageCache[photoPath] = await file.readAsBytes();
            }
          } catch (_) {
            // ignore image load errors for PDF generation
            debugPrint('Failed to load image at $photoPath');
          }
        }
      }
    }
    // --- YOUR DEBUG CODE IS HERE ---
    // debugPrint('\n--- DEBUG PAYLOAD CONTENTS START ---');
    // debugPrint(JsonEncoder.withIndent('  ').convert(payload));
    // debugPrint('--- DEBUG PAYLOAD CONTENTS END ---\n');

    final pdfDoc = pw.Document();
    pdfDoc.addPage(
      pw.MultiPage(
        pageFormat: pdf.PdfPageFormat.a4,
        build: (pw.Context ctx) {
          final List<pw.Widget> widgets = [];
          widgets.add(
            pw.Header(
              level: 0,
              child: pw.Text(
                payload['projectName']?.toString() ??
                    'Project Conceptions India',
                style: const pw.TextStyle(fontSize: 24),
              ),
            ),
          );
          widgets.add(pw.SizedBox(height: 6));
          final formatter = DateFormat('dd/MM/yyyy  hh:mm a');
          widgets
              .add(pw.Text('Generated: ${formatter.format(DateTime.now())}'));
          widgets.add(pw.SizedBox(height: 12));
          if (((payload['collectedFinishes'] as Map<String, dynamic>?) ?? {})
              .isEmpty) {
            widgets.add(
              pw.Text(
                'No finishes recorded.',
                style: const pw.TextStyle(fontSize: 12),
              ),
            );
          } else {
            ((payload['collectedFinishes'] as Map<String, dynamic>?) ?? {})
                .forEach((key, list) {
              final finalName = getFriendlyNameFromKey(key, payload);
              widgets.add(
                pw.Text(
                  finalName,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              );
              widgets.add(pw.SizedBox(height: 6));

              for (final item in (list as List)) {
                widgets.add(
                  pw.Text(
                    'Furniture: ${item['furniture'] ?? ''}',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                );
                widgets.add(
                  pw.Text(
                    'Type: ${item['type'] ?? ''}    Brand: ${item['brand'] ?? ''}',
                  ),
                );
                widgets.add(
                  pw.Text(
                    'Book Name / Folder name: ${item['folder'] ?? ''}',
                  ),
                );
                widgets.add(pw.SizedBox(height: 6));
                widgets.add(
                  pw.Text(
                    'Code: ${item['code'] ?? ''}',
                  ),
                );
                widgets.add(pw.SizedBox(height: 6));

                widgets.add(
                  pw.Text(
                    'Page: ${item['page'] ?? ''}',
                  ),
                );

                final photoPath = (item['photo'] ?? '').toString();
                if (photoPath.isNotEmpty && imageCache.containsKey(photoPath)) {
                  try {
                    widgets.add(
                      pw.Align(
                        alignment: pw.Alignment.topRight,
                        child: pw.Image(
                          pw.MemoryImage(imageCache[photoPath]!),
                          height: 120,
                        ),
                      ),
                    );
                    widgets.add(pw.SizedBox(height: 6));
                  } catch (_) {
                    // ignore image drawing errors
                  }
                }

                if ((item['remarks'] ?? '').toString().isNotEmpty) {
                  widgets.add(
                    pw.Text(
                      'Remarks: ${item['remarks']}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  );
                }

                widgets.add(pw.Divider());
              }

              widgets.add(pw.SizedBox(height: 10));
            });
          }

          return widgets;
        },
      ),
    );

    return pdfDoc.save();
  }

  // create PDF and open share/print sheet
  Future<void> _generatePdfAndShare(
    BuildContext context,
    Map<String, dynamic> payload,
  ) async {
    try {
      final bytes = await _buildPdfBytes(payload);
      final rawTitle = (payload['projectName'] ?? 'project').toString();
      final filename =
          '${rawTitle.replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '_')}.pdf';
      await Printing.sharePdf(bytes: bytes, filename: filename);
    } catch (e) {
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(SnackBar(content: Text('PDF generation failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 110),
              const SizedBox(height: 25),
              const Text(
                "Thank You!",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Your project has been successfully saved.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 40),

              // ------- Generate PDF Button -------
              GestureDetector(
                onTap: () async {
                  debugPrint("Generating PDF...");
                  await _generatePdfAndShare(context, projectData);
                },
                child: Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF26C6F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text(
                      "Generate PDF",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ------- Go to Dashboard Button -------
              GestureDetector(
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const ProjectsPage()),
                    (route) => false,
                  );
                },
                child: Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white30),
                  ),
                  child: const Center(
                    child: Text(
                      "Go to Project Dashboard",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
