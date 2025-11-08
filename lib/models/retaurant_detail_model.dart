// To parse this JSON data, do
//
//     final restaurantDetailModel = restaurantDetailModelFromJson(jsonString);

import 'dart:convert';

RestaurantDetailModel restaurantDetailModelFromJson(String str) => RestaurantDetailModel.fromJson(json.decode(str));

String restaurantDetailModelToJson(RestaurantDetailModel data) => json.encode(data.toJson());

class RestaurantDetailModel {
  final int? status;
  final String? message;
  final RestaurantInfo? details;
  final List<PhotosList>? photosList;
  final List<MenuList>? menuList;

  RestaurantDetailModel({this.status, this.message, this.details, this.photosList, this.menuList});

  factory RestaurantDetailModel.fromJson(Map<String, dynamic> json) {
    print("==>> ${json["details"]}");
    return RestaurantDetailModel(
      status: json["status"],
      message: json["message"],
      details: json["details"] == null ? null : RestaurantInfo.fromJson(json["details"]),
      photosList: json["photosList"] == null ? [] : List<PhotosList>.from(json["photosList"]!.map((x) => PhotosList.fromJson(x))),
      menuList: json["menuList"] == null ? [] : List<MenuList>.from(json["menuList"]!.map((x) => MenuList.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "details": details?.toJson(),
    "photosList": photosList == null ? [] : List<dynamic>.from(photosList!.map((x) => x.toJson())),
    "menuList": menuList == null ? [] : List<dynamic>.from(menuList!.map((x) => x.toJson())),
  };
}

class RestaurantInfo {
  final int? id;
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
  final int? offer;
  final String? rating;
  final int? gst;
  final String? discountType;

  RestaurantInfo({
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
    this.gst,
    this.discountType,
  });

  factory RestaurantInfo.fromJson(Map<String, dynamic> json) {
    print("===>>> ${json["restaurant_id"]}");
    return RestaurantInfo(
      id: json["id"],
      restaurantId: json["restaurant_id"],
      restaurantName: json["restaurant_name"],
      address: json["address"],
      state: json["state"],
      city: json["city"],
      email: json["email"],
      mobile: json["mobile"],
      restaurantUserName: json["restaurant_user_name"],
      status: json["status"],
      createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
      image: json["image"],
      offer: json["offer"] is int ? json["offer"] : (json["offer"] is String ? int.tryParse(json["offer"]) : null),
      rating: json["rating"],
      gst: json["gst"] is int ? json["gst"] : (json["gst"] is String ? int.tryParse(json["gst"]) : null),
      discountType: json["discountType"],
    );
  }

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
    "gst": gst,
    "discountType": discountType,
  };
}

class MenuList {
  final int? id;
  final String? menuName;
  final dynamic price; // Can be int or String for backward compatibility
  final String? photo;
  final String? dishType;
  final String? shortDesc;
  final int? restaurantId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? image;
  int qty;

  MenuList({
    this.id,
    this.menuName,
    this.price,
    this.photo,
    this.dishType,
    this.shortDesc,
    this.restaurantId,
    this.createdAt,
    this.updatedAt,
    this.image,
    this.qty = 0,
  });

  factory MenuList.fromJson(Map<String, dynamic> json) => MenuList(
    id: json["id"],
    menuName: json["menu_name"],
    price: json["price"], // Keep as dynamic to handle both int and String
    photo: json["photo"],
    dishType: json["dish_type"],
    shortDesc: json["short_desc"],
    restaurantId: json["restaurant_id"] is int ? json["restaurant_id"] : (json["restaurant_id"] is String ? int.tryParse(json["restaurant_id"]) : null),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    image: json["image"],
    qty: json["qty"] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "menu_name": menuName,
    "price": price,
    "photo": photo,
    "dish_type": dishType,
    "short_desc": shortDesc,
    "restaurant_id": restaurantId,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "image": image,
  };

  int get priceAsInt {
    if (price is int) return price as int;
    if (price is String) return int.tryParse(price) ?? 0;
    return 0;
  }
}

class PhotosList {
  final int? id;
  final int? restaurantId;
  final String? filename;
  final String? originalName;
  final String? mimeType;
  final dynamic size;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? image;

  PhotosList({this.id, this.restaurantId, this.filename, this.originalName, this.mimeType, this.size, this.createdAt, this.updatedAt, this.image});

  factory PhotosList.fromJson(Map<String, dynamic> json) => PhotosList(
    id: json["id"],
    restaurantId: json["restaurant_id"] is int ? json["restaurant_id"] : (json["restaurant_id"] is String ? int.tryParse(json["restaurant_id"]) : null),
    filename: json["filename"],
    originalName: json["original_name"],
    mimeType: json["mime_type"],
    size: json["size"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    image: json["image"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "restaurant_id": restaurantId,
    "filename": filename,
    "original_name": originalName,
    "mime_type": mimeType,
    "size": size,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "image": image,
  };
}
