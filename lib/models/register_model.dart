// To parse this JSON data, do
//
//     final registerModel = registerModelFromJson(jsonString);

import 'dart:convert';

RegisterModel registerModelFromJson(String str) => RegisterModel.fromJson(json.decode(str));

String registerModelToJson(RegisterModel data) => json.encode(data.toJson());

class RegisterModel {
  final int? status;
  final String? message;
  final String? token;
  final User? user;

  RegisterModel({this.status, this.message, this.token, this.user});

  factory RegisterModel.fromJson(Map<String, dynamic> json) => RegisterModel(
    status: json["status"],
    message: json["message"],
    token: json["token"],
    user: json["user"] == null ? null : User.fromJson(json["user"]),
  );

  Map<String, dynamic> toJson() => {"status": status, "message": message, "token": token, "user": user?.toJson()};
}

class User {
  final String? email;
  final String? customerName;
  final String? mobile;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final DateTime? updatedAt;
  final DateTime? createdAt;
  final int? id;

  User({this.email, this.customerName, this.mobile, this.address, this.city, this.state, this.country, this.updatedAt, this.createdAt, this.id});

  factory User.fromJson(Map<String, dynamic> json) => User(
    email: json["email"],
    customerName: json["customer_name"],
    mobile: json["mobile"],
    address: json["address"],
    city: json["city"],
    state: json["state"],
    country: json["country"],
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    id: json["id"],
  );

  Map<String, dynamic> toJson() => {
    "email": email,
    "customer_name": customerName,
    "mobile": mobile,
    "address": address,
    "city": city,
    "state": state,
    "country": country,
    "updated_at": updatedAt?.toIso8601String(),
    "created_at": createdAt?.toIso8601String(),
    "id": id,
  };
}
