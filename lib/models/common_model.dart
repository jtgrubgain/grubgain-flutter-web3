// To parse this JSON data, do
//
//     final commonModel = commonModelFromJson(jsonString);

import 'dart:convert';

CommonModel commonModelFromJson(String str) => CommonModel.fromJson(json.decode(str));

String commonModelToJson(CommonModel data) => json.encode(data.toJson());

class CommonModel {
  final int? status;
  final String? message;
  final bool? userExists;

  CommonModel({this.status, this.message, this.userExists});

  factory CommonModel.fromJson(Map<String, dynamic> json) =>
      CommonModel(status: json["status"], message: json["message"], userExists: json["user_exists"] ?? (json["is_exists"] == 1));

  Map<String, dynamic> toJson() => {"status": status, "message": message, "user_exists": userExists};
}
