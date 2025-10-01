// To parse this JSON data, do
//
//     final customerModel = customerModelFromJson(jsonString);

import 'dart:convert';

CustomerModel customerModelFromJson(String str) => CustomerModel.fromJson(json.decode(str));

String customerModelToJson(CustomerModel data) => json.encode(data.toJson());

class CustomerModel {
  final int? status;
  final String? message;
  final Details? details;

  CustomerModel({this.status, this.message, this.details});

  factory CustomerModel.fromJson(Map<String, dynamic> json) =>
      CustomerModel(status: json["status"], message: json["message"], details: json["details"] == null ? null : Details.fromJson(json["details"]));

  Map<String, dynamic> toJson() => {"status": status, "message": message, "details": details?.toJson()};
}

class Details {
  final int? id;
  final String? customerName;
  final String? address;
  final String? state;
  final String? city;
  final String? country;
  final String? email;
  final dynamic mobile;

  Details({this.id, this.customerName, this.address, this.state, this.city, this.country, this.email, this.mobile});

  factory Details.fromJson(Map<String, dynamic> json) => Details(
    id: json["id"],
    customerName: json["customer_name"],
    address: json["address"],
    state: json["state"],
    city: json["city"],
    country: json["country"],
    email: json["email"],
    mobile: json["mobile"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "customer_name": customerName,
    "address": address,
    "state": state,
    "city": city,
    "country": country,
    "email": email,
    "mobile": mobile,
  };
}
