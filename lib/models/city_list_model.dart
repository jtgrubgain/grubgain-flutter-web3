// To parse this JSON data, do
//
//     final cityListModel = cityListModelFromJson(jsonString);

import 'dart:convert';

CityListModel cityListModelFromJson(String str) => CityListModel.fromJson(json.decode(str));

String cityListModelToJson(CityListModel data) => json.encode(data.toJson());

class CityListModel {
  final int? status;
  final String? message;
  final List<CityItem>? list;

  CityListModel({this.status, this.message, this.list});

  factory CityListModel.fromJson(Map<String, dynamic> json) => CityListModel(
    status: json["status"],
    message: json["message"],
    list: json["list"] == null ? [] : List<CityItem>.from(json["list"]!.map((x) => CityItem.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "list": list == null ? [] : List<dynamic>.from(list!.map((x) => x.toJson())),
  };
}

class CityItem {
  final String? city;

  CityItem({this.city});

  factory CityItem.fromJson(Map<String, dynamic> json) => CityItem(city: json["city"]);

  Map<String, dynamic> toJson() => {"city": city};
}
