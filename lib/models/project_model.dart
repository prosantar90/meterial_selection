// lib/models/project_model.dart

class FinishOption {
  String photoPath;
  String type;
  String brand;
  String folder;
  String code;
  String pageNo;
  String edgeBandBrand;
  String edgeBandCode;
  String remarks;

  FinishOption({
    this.photoPath = '',
    this.type = '',
    this.brand = '',
    this.folder = '',
    this.code = '',
    this.pageNo = '',
    this.edgeBandBrand = '',
    this.edgeBandCode = '',
    this.remarks = '',
  });

  Map<String, dynamic> toJson() {
    return {
      "photoPath": photoPath,
      "type": type,
      "brand": brand,
      "folder": folder,
      "code": code,
      "pageNo": pageNo,
      "edgeBandBrand": edgeBandBrand,
      "edgeBandCode": edgeBandCode,
      "remarks": remarks,
    };
  }
}

class Furniture {
  String name;
  List<FinishOption> finishes;

  Furniture({required this.name, List<FinishOption>? finishes})
    : finishes = finishes ?? [];

  Map<String, dynamic> toJson() {
    return {"name": name, "finishes": finishes.map((f) => f.toJson()).toList()};
  }
}

class RoomModel {
  String name;
  List<Furniture> furnitures;

  RoomModel({required this.name, List<Furniture>? furnitures})
    : furnitures = furnitures ?? [];

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "furnitures": furnitures.map((f) => f.toJson()).toList(),
    };
  }
}

class FloorModel {
  String title;
  List<RoomModel> rooms;

  FloorModel({required this.title, List<RoomModel>? rooms})
    : rooms = rooms ?? [];

  Map<String, dynamic> toJson() {
    return {"title": title, "rooms": rooms.map((r) => r.toJson()).toList()};
  }
}

class ProjectModel {
  String date;
  String clientName;
  String projectName;
  String projectId;
  String designer;
  List<FloorModel> floors;

  ProjectModel({
    required this.date,
    required this.clientName,
    required this.projectName,
    required this.projectId,
    required this.designer,
    List<FloorModel>? floors,
  }) : floors = floors ?? [];

  Map<String, dynamic> toJson() {
    return {
      "date": date,
      "clientName": clientName,
      "projectName": projectName,
      "projectId": projectId,
      "designer": designer,
      "floors": floors.map((f) => f.toJson()).toList(),
    };
  }
}
