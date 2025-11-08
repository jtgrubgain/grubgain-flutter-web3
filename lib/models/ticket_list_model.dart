// To parse this JSON data, do
//
//     final ticketListModel = ticketListModelFromJson(jsonString);

import 'dart:convert';

TicketListModel ticketListModelFromJson(String str) => TicketListModel.fromJson(json.decode(str));

String ticketListModelToJson(TicketListModel data) => json.encode(data.toJson());

class TicketListModel {
  final int? status;
  final String? message;
  final List<TicketElement>? lists;

  TicketListModel({this.status, this.message, this.lists});

  factory TicketListModel.fromJson(Map<String, dynamic> json) => TicketListModel(
        status: json["status"],
        message: json["message"],
        lists: json["lists"] == null ? [] : List<TicketElement>.from(json["lists"]!.map((x) => TicketElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "lists": lists == null ? [] : List<dynamic>.from(lists!.map((x) => x.toJson())),
      };
}

class TicketElement {
  final int? id;
  final String? subject;
  final String? ticketId;
  final String? query;
  final int? customerId;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TicketElement({
    this.id,
    this.subject,
    this.ticketId,
    this.query,
    this.customerId,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory TicketElement.fromJson(Map<String, dynamic> json) => TicketElement(
        id: json["id"],
        subject: json["subject"],
        ticketId: json["ticket_id"],
        query: json["query"],
        customerId: json["customer_id"],
        status: json["status"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "subject": subject,
        "ticket_id": ticketId,
        "query": query,
        "customer_id": customerId,
        "status": status,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
