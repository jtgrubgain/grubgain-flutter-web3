// To parse this JSON data, do
//
//     final feedbackListModel = feedbackListModelFromJson(jsonString);

import 'dart:convert';

FeedbackListModel feedbackListModelFromJson(String str) => FeedbackListModel.fromJson(json.decode(str));

String feedbackListModelToJson(FeedbackListModel data) => json.encode(data.toJson());

class FeedbackListModel {
  final int? status;
  final String? message;
  final List<ListElement>? lists;

  FeedbackListModel({this.status, this.message, this.lists});

  factory FeedbackListModel.fromJson(Map<String, dynamic> json) => FeedbackListModel(
    status: json["status"],
    message: json["message"],
    lists: json["lists"] == null ? [] : List<ListElement>.from(json["lists"]!.map((x) => ListElement.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "lists": lists == null ? [] : List<dynamic>.from(lists!.map((x) => x.toJson())),
  };
}

class ListElement {
  final int? id;
  final int? customerId;
  final String? orderId;
  final int? restaurantId;
  final String? restaurant;
  final int? rating;
  final String? comment;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ListElement({
    this.id,
    this.customerId,
    this.orderId,
    this.restaurantId,
    this.restaurant,
    this.rating,
    this.comment,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory ListElement.fromJson(Map<String, dynamic> json) => ListElement(
    id: json["id"],
    customerId: json["customer_id"],
    orderId: json["order_id"],
    restaurantId: json["restaurant_id"],
    restaurant: json["restaurant"],
    rating: json["rating"],
    comment: json["comment"],
    status: json["status"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "customer_id": customerId,
    "order_id": orderId,
    "restaurant_id": restaurantId,
    "restaurant": restaurant,
    "rating": rating,
    "comment": comment,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
