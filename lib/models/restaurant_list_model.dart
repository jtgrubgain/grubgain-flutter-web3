// To parse this JSON data, do
//
//     final restaurantListModel = restaurantListModelFromJson(jsonString);

import 'dart:convert';

RestaurantListModel restaurantListModelFromJson(String str) => RestaurantListModel.fromJson(json.decode(str));

String restaurantListModelToJson(RestaurantListModel data) => json.encode(data.toJson());

class RestaurantListModel {
  final int? status;
  final String? message;
  final List<RetaurantItem>? lists;

  RestaurantListModel({this.status, this.message, this.lists});

  factory RestaurantListModel.fromJson(Map<String, dynamic> json) => RestaurantListModel(
    status: json["status"],
    message: json["message"],
    lists: json["lists"] == null ? [] : List<RetaurantItem>.from(json["lists"]!.map((x) => RetaurantItem.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "lists": lists == null ? [] : List<dynamic>.from(lists!.map((x) => x.toJson())),
  };
}

class RetaurantItem {
  final String? id;
  final String? restaurantId;
  final String? restaurantName;
  final String? address;
  final String? state;
  final String? city;
  final String? email;
  final String? mobile;
  final String? restaurantUserName;
  final String? status;
  final DateTime? createdAt;
  final String? image;
  final String? offer;
  final String? rating;

  RetaurantItem({
    this.id,
    this.restaurantId,
    this.restaurantName,
    this.address,
    this.state,
    this.city,
    this.email,
    this.mobile,
    this.restaurantUserName,
    this.status,
    this.createdAt,
    this.image,
    this.offer,
    this.rating,
  });

  factory RetaurantItem.fromJson(Map<String, dynamic> json) => RetaurantItem(
    id: json["id"]?.toString(),
    restaurantId: json["restaurant_id"]?.toString(),
    restaurantName: json["restaurant_name"],
    address: json["address"],
    state: json["state"],
    city: json["city"],
    email: json["email"],
    mobile: json["mobile"]?.toString(),
    restaurantUserName: json["restaurant_user_name"],
    status: json["status"]?.toString(),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    image: json["image"],
    offer: json["offer"]?.toString(),
    rating: json["rating"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "restaurant_id": restaurantId,
    "restaurant_name": restaurantName,
    "address": address,
    "state": state,
    "city": city,
    "email": email,
    "mobile": mobile,
    "restaurant_user_name": restaurantUserName,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "image": image,
    "offer": offer,
    "rating": rating,
  };
}
