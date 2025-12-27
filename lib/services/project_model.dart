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

  Map<String, dynamic> toJson() => {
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

  factory FinishOption.fromJson(Map<String, dynamic> json) => FinishOption(
    photoPath: json["photoPath"] ?? '',
    type: json["type"] ?? '',
    brand: json["brand"] ?? '',
    folder: json["folder"] ?? '',
    code: json["code"] ?? '',
    pageNo: json["pageNo"] ?? '',
    edgeBandBrand: json["edgeBandBrand"] ?? '',
    edgeBandCode: json["edgeBandCode"] ?? '',
    remarks: json["remarks"] ?? '',
  );
}

class Furniture {
  String name;
  List<FinishOption> finishes;

  Furniture({required this.name, List<FinishOption>? finishes})
    : finishes = finishes ?? [];

  Map<String, dynamic> toJson() => {
    "name": name,
    "finishes": finishes.map((e) => e.toJson()).toList(),
  };

  factory Furniture.fromJson(Map<String, dynamic> json) => Furniture(
    name: json["name"],
    finishes: (json["finishes"] as List<dynamic>)
        .map((e) => FinishOption.fromJson(e))
        .toList(),
  );
}

class RoomModel {
  String name;
  List<Furniture> furnitures;

  RoomModel({required this.name, List<Furniture>? furnitures})
    : furnitures = furnitures ?? [];

  Map<String, dynamic> toJson() => {
    "name": name,
    "furnitures": furnitures.map((e) => e.toJson()).toList(),
  };

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
    name: json["name"],
    furnitures: (json["furnitures"] as List<dynamic>)
        .map((e) => Furniture.fromJson(e))
        .toList(),
  );
}

class FloorModel {
  String title;
  List<RoomModel> rooms;

  FloorModel({required this.title, List<RoomModel>? rooms})
    : rooms = rooms ?? [];

  Map<String, dynamic> toJson() => {
    "title": title,
    "rooms": rooms.map((e) => e.toJson()).toList(),
  };

  factory FloorModel.fromJson(Map<String, dynamic> json) => FloorModel(
    title: json["title"],
    rooms: (json["rooms"] as List<dynamic>)
        .map((e) => RoomModel.fromJson(e))
        .toList(),
  );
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

  Map<String, dynamic> toJson() => {
    "date": date,
    "clientName": clientName,
    "projectName": projectName,
    "projectId": projectId,
    "designer": designer,
    "floors": floors.map((e) => e.toJson()).toList(),
  };

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
    date: json["date"],
    clientName: json["clientName"],
    projectName: json["projectName"],
    projectId: json["projectId"],
    designer: json["designer"],
    floors: (json["floors"] as List<dynamic>)
        .map((e) => FloorModel.fromJson(e))
        .toList(),
  );
}
