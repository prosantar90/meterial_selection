import 'package:flutter/material.dart';
import 'models/project_model.dart';
import 'finishes_page.dart';

class FloorsPage extends StatefulWidget {
  final ProjectModel project;

  const FloorsPage({super.key, required this.project});
  @override
  State<FloorsPage> createState() => _FloorsPageState();
}

class _FloorsPageState extends State<FloorsPage> {
  int numberOfFloors = 1;
  List<Map<String, dynamic>> floorsData = [];

  @override
  void initState() {
    super.initState();
    numberOfFloors = 1;
    floorsData = List.generate(
      1,
      (_) => {
        "rooms": 1,
        "roomNames": ["Room 1"],
      },
    );
  }

  void updateFloors(int count) {
    setState(() {
      numberOfFloors = count;
      // keep a copy of existing data so we can preserve values safely
      final old = List<Map<String, dynamic>>.from(floorsData);

      floorsData = List.generate(count, (i) {
        if (i < old.length) {
          // return a shallow copy to avoid accidental shared references
          return Map<String, dynamic>.from(old[i]);
        }
        return {
          "rooms": 1,
          "roomNames": ["Room 1"],
        };
      });
    });
  }

  void updateRooms(int floorIndex, int roomCount) {
    setState(() {
      floorsData[floorIndex]["rooms"] = roomCount;

      List<String> names = floorsData[floorIndex]["roomNames"];

      if (roomCount > names.length) {
        for (int i = names.length; i < roomCount; i++) {
          names.add("Room ${i + 1}");
        }
      } else {
        names = names.sublist(0, roomCount);
      }

      floorsData[floorIndex]["roomNames"] = names;
    });
  }

  // ...existing code...
  void saveFloors() {
    final updatedFloors = <FloorModel>[];

    for (int i = 0; i < numberOfFloors; i++) {
      updatedFloors.add(
        FloorModel(
          title: "Floor ${i + 1}",
          rooms: List.generate(
            floorsData[i]["rooms"],
            (r) =>
                RoomModel(name: floorsData[i]["roomNames"][r], furnitures: []),
          ),
        ),
      );
    }

    widget.project.floors = updatedFloors;

    // pick first floor & first room safely
    final String firstFloorName =
        updatedFloors.isNotEmpty ? updatedFloors[0].title : '';
    final String firstRoomName =
        (updatedFloors.isNotEmpty && updatedFloors[0].rooms.isNotEmpty)
            ? updatedFloors[0].rooms[0].name
            : '';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FinishesPage(
          project: widget.project,
          floorName: firstFloorName,
          roomName: firstRoomName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1214),
      appBar: AppBar(
        title: const Text(
          "Floors & Rooms",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F1214),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "No of Floors",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF152528),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                onChanged: (value) {
                  int count = int.tryParse(value) ?? 1;
                  if (count < 1) count = 1;
                  updateFloors(count);
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "1",
                  hintStyle: TextStyle(color: Colors.white54),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// FLOOR LIST
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: numberOfFloors,
              itemBuilder: (context, floorIndex) {
                return buildFloorCard(floorIndex);
              },
            ),

            const SizedBox(height: 30),
            GestureDetector(
              onTap: saveFloors,
              child: Container(
                height: 55,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF26C6F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text(
                    "Save Floors",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget buildFloorCard(int floorIndex) {
    int roomCount = floorsData[floorIndex]["rooms"];
    List<String> roomNames = floorsData[floorIndex]["roomNames"];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF162325),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Floor ${floorIndex + 1}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          /// Number of rooms
          const Text(
            "Number of rooms",
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF152528),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                int count = int.tryParse(value) ?? 1;
                if (count < 1) count = 1;
                updateRooms(floorIndex, count);
              },
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: "$roomCount",
                hintStyle: const TextStyle(color: Colors.white38),
              ),
            ),
          ),

          const SizedBox(height: 15),

          /// Room name fields
          Column(
            children: List.generate(roomCount, (roomIndex) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Name of room ${roomIndex + 1}",
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF152528),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      onChanged: (value) {
                        floorsData[floorIndex]["roomNames"][roomIndex] = value;
                      },
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        hintText: roomNames[roomIndex],
                        hintStyle: const TextStyle(color: Colors.white38),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
