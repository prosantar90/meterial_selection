import 'package:flutter/material.dart';
import 'models/project_model.dart';

class SelectRoomPage extends StatefulWidget {
  final FloorModel floor;
  final int floorIndex;
  const SelectRoomPage({
    super.key,
    required this.floor,
    required this.floorIndex,
  });

  @override
  State<SelectRoomPage> createState() => _SelectRoomPageState();
}

class _SelectRoomPageState extends State<SelectRoomPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1214),
        title: Text(widget.floor.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: widget.floor.rooms.length,
                itemBuilder: (ctx, rIndex) {
                  final room = widget.floor.rooms[rIndex];
                  return Card(
                    color: const Color(0xFF152528),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(
                        room.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${room.furnitures.length} furnitures',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.add, color: Colors.white),
                            onPressed: () async {
                              // open Add Furniture dialog
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddFurniturePage(roomName: room.name),
                                ),
                              );
                              if (result != null && result is Furniture) {
                                setState(() {
                                  room.furnitures.add(result);
                                });
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.open_in_new,
                              color: Colors.white70,
                            ),
                            onPressed: () {
                              // open furniture list for this room
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FurnitureListPage(room: room),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {'floor': widget.floor});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26C6F9),
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Page to add a furniture with finishes
class AddFurniturePage extends StatefulWidget {
  final String roomName;
  const AddFurniturePage({super.key, required this.roomName});

  @override
  State<AddFurniturePage> createState() => _AddFurniturePageState();
}

class _AddFurniturePageState extends State<AddFurniturePage> {
  final nameCtrl = TextEditingController();
  final List<FinishOption> finishes = [];

  void addFinish() async {
    final finish = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FinishOptionPage()),
    );
    if (finish != null && finish is FinishOption) {
      setState(() => finishes.add(finish));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1214),
        title: const Text('Add Furniture'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Furniture Name',
                filled: true,
                fillColor: Color(0xFF152528),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: addFinish,
              icon: const Icon(Icons.add),
              label: const Text('Add Finish Option'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26C6F9),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: finishes.length,
                itemBuilder: (ctx, i) {
                  final f = finishes[i];
                  return Card(
                    color: const Color(0xFF162325),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(
                        f.type.isNotEmpty ? f.type : 'Finish ${i + 1}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        f.brand.isNotEmpty ? f.brand : '',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final furniture = Furniture(
                  name: nameCtrl.text.isEmpty ? 'Untitled' : nameCtrl.text,
                  finishes: finishes,
                );
                Navigator.pop(context, furniture);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26C6F9),
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('Save Furniture'),
            ),
          ],
        ),
      ),
    );
  }
}

// Page to show all furnitures and their finishes
class FurnitureListPage extends StatelessWidget {
  final RoomModel room;
  const FurnitureListPage({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1214),
        title: Text(room.name),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: room.furnitures.length,
        itemBuilder: (ctx, i) {
          final f = room.furnitures[i];
          return Card(
            color: const Color(0xFF162325),
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    f.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...f.finishes.map(
                    (fin) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        'Finish: ${fin.type} ${fin.brand}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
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

// A minimal Finish Option form (Step 3 form). Expand fields to match your screenshot.
class FinishOptionPage extends StatefulWidget {
  const FinishOptionPage({super.key});

  @override
  State<FinishOptionPage> createState() => _FinishOptionPageState();
}

class _FinishOptionPageState extends State<FinishOptionPage> {
  final typeCtrl = TextEditingController();
  final brandCtrl = TextEditingController();
  final folderCtrl = TextEditingController();
  final codeCtrl = TextEditingController();
  final pageNoCtrl = TextEditingController();
  final edgeBandBrandCtrl = TextEditingController();
  final edgeBandCodeCtrl = TextEditingController();
  final remarksCtrl = TextEditingController();
  String photoPath = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1214),
        title: const Text('Finish Option'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Photo placeholder
            GestureDetector(
              onTap: () {
                // For now, this is a placeholder. You can integrate image_picker later.
                setState(() => photoPath = 'picked-image-placeholder');
              },
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF213038),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    photoPath.isEmpty ? 'Click to add photo' : 'Photo added',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: typeCtrl,
              decoration: inputDecoration('Type'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: brandCtrl,
              decoration: inputDecoration('Brand'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: folderCtrl,
              decoration: inputDecoration('Folder/Book Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: codeCtrl,
              decoration: inputDecoration('Code'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: pageNoCtrl,
              decoration: inputDecoration('Page No'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: edgeBandBrandCtrl,
              decoration: inputDecoration('EdgeBand Brand'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: edgeBandCodeCtrl,
              decoration: inputDecoration('EdgeBand Code'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: remarksCtrl,
              decoration: inputDecoration('Remarks'),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final finish = FinishOption(
                  photoPath: photoPath,
                  type: typeCtrl.text,
                  brand: brandCtrl.text,
                  folder: folderCtrl.text,
                  code: codeCtrl.text,
                  pageNo: pageNoCtrl.text,
                  edgeBandBrand: edgeBandBrandCtrl.text,
                  edgeBandCode: edgeBandCodeCtrl.text,
                  remarks: remarksCtrl.text,
                );
                Navigator.pop(context, finish);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26C6F9),
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('Save Finish'),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white70),
    filled: true,
    fillColor: const Color(0xFF152528),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
  );
}
