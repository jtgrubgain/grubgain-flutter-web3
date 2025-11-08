// To parse this JSON data, do
//
//     final billModel = billModelFromJson(jsonString);

import 'dart:convert';

BillModel billModelFromJson(String str) => BillModel.fromJson(json.decode(str));

String billModelToJson(BillModel data) => json.encode(data.toJson());

class BillModel {
  final int? status;
  final String? message;
  final List<ListElement>? list;

  BillModel({this.status, this.message, this.list});

  factory BillModel.fromJson(Map<String, dynamic> json) => BillModel(
    status: json["status"],
    message: json["message"],
    list: json["list"] == null ? [] : List<ListElement>.from(json["list"]!.map((x) => ListElement.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "list": list == null ? [] : List<dynamic>.from(list!.map((x) => x.toJson())),
  };
}

class ListElement {
  final int? id;
  final int? restaurantId;
  final int? customerId;
  final String? invoiceId;
  final String? txnAmount;
  final dynamic discountPercentage;
  final String? discountAmount;
  final int? taxPercent;
  final String? taxAmount;
  final String? tipAmount;
  final String? totalAmount;
  final DateTime? createdAt;
  final String? status;
  final Restaurant? restaurant;
  final List<MenuList>? menuList;
  final int? feedback;

final String? paymentStatus;
  ListElement({
    this.id,
    this.restaurantId,
    this.customerId,
    this.invoiceId,
    this.txnAmount,
    this.discountPercentage,
    this.discountAmount,
    this.taxPercent,
    this.taxAmount,
    this.tipAmount,
    this.totalAmount,
    this.createdAt,
    this.paymentStatus,
    this.status,
    this.restaurant,
    this.menuList,
    this.feedback,
  });

  factory ListElement.fromJson(Map<String, dynamic> json) => ListElement(
    id: json["id"],
    restaurantId: json["restaurant_id"],
    customerId: json["customer_id"],
    invoiceId: json["invoice_id"],
    txnAmount: json["txn_amount"],
    discountPercentage: json["discount_percentage"],
    discountAmount: json["discount_amount"],
    taxPercent: json["tax_percent"],
    taxAmount: json["tax_amount"],
    paymentStatus: json["payment_status"]?.toString(),
    tipAmount: json["tip_amount"],
    totalAmount: json["total_amount"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    status: json["status"]?.toString(),
    restaurant: json["restaurant"] == null ? null : Restaurant.fromJson(json["restaurant"]),
    menuList: json["menu_list"] == null ? [] : List<MenuList>.from(json["menu_list"]!.map((x) => MenuList.fromJson(x))),
    feedback: json["feedback"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "restaurant_id": restaurantId,
    "customer_id": customerId,
    "invoice_id": invoiceId,
    "txn_amount": txnAmount,
    "discount_percentage": discountPercentage,
    "discount_amount": discountAmount,
    "tax_percent": taxPercent,
    "payment_status": paymentStatus,
    "tax_amount": taxAmount,
    "tip_amount": tipAmount,
    "total_amount": totalAmount,
    "created_at": createdAt?.toIso8601String(),
    "status": status,
    "restaurant": restaurant?.toJson(),
    "menu_list": menuList == null ? [] : List<dynamic>.from(menuList!.map((x) => x.toJson())),
    "feedback": feedback,
  };
}

class MenuList {
  final int? id;
  final int? trxnId;
  final String? menuName;
  final int? price;
  final int? qty;
  final int? totalPrice;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MenuList({this.id, this.trxnId, this.menuName, this.price, this.qty, this.totalPrice, this.createdAt, this.updatedAt});

  factory MenuList.fromJson(Map<String, dynamic> json) => MenuList(
    id: json["id"],
    trxnId: json["trxn_id"],
    menuName: json["menu_name"],
    price: json["price"],
    qty: json["qty"],
    totalPrice: json["total_price"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "trxn_id": trxnId,
    "menu_name": menuName,
    "price": price,
    "qty": qty,
    "total_price": totalPrice,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

class Restaurant {
  final int? id;
  final String? restaurantId;
  final String? restaurantName;
  final String? address;
  final String? state;
  final dynamic district;
  final String? city;
  final dynamic postalCode;
  final dynamic region;
  final int? country;
  final dynamic currency;
  final String? email;
  final dynamic emailVerifiedAt;
  final String? mobile;
  final dynamic mobileVerifiedAt;
  final dynamic referralCode;
  final dynamic referredByCode;
  final dynamic membershipId;
  final dynamic restaurantLogo;
  final String? restaurantUserName;
  final String? password;
  final String? status;
  final String? comment;
  final dynamic iudFlag;
  final DateTime? createdAt;
  final int? createdBy;
  final DateTime? updatedAt;
  final int? updatedBy;

  Restaurant({
    this.id,
    this.restaurantId,
    this.restaurantName,
    this.address,
    this.state,
    this.district,
    this.city,
    this.postalCode,
    this.region,
    this.country,
    this.currency,
    this.email,
    this.emailVerifiedAt,
    this.mobile,
    this.mobileVerifiedAt,
    this.referralCode,
    this.referredByCode,
    this.membershipId,
    this.restaurantLogo,
    this.restaurantUserName,
    this.password,
    this.status,
    this.comment,
    this.iudFlag,
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
    id: json["id"],
    restaurantId: json["restaurant_id"],
    restaurantName: json["restaurant_name"],
    address: json["address"],
    state: json["state"],
    district: json["district"],
    city: json["city"],
    postalCode: json["postal_code"],
    region: json["region"],
    country: json["country"],
    currency: json["currency"],
    email: json["email"],
    emailVerifiedAt: json["email_verified_at"],
    mobile: json["mobile"],
    mobileVerifiedAt: json["mobile_verified_at"],
    referralCode: json["referral_code"],
    referredByCode: json["referred_by_code"],
    membershipId: json["membership_id"],
    restaurantLogo: json["restaurant_logo"],
    restaurantUserName: json["restaurant_user_name"],
    password: json["password"],
    status: json["status"],
    comment: json["comment"],
    iudFlag: json["iud_flag"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    createdBy: json["created_by"],
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    updatedBy: json["updated_by"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "restaurant_id": restaurantId,
    "restaurant_name": restaurantName,
    "address": address,
    "state": state,
    "district": district,
    "city": city,
    "postal_code": postalCode,
    "region": region,
    "country": country,
    "currency": currency,
    "email": email,
    "email_verified_at": emailVerifiedAt,
    "mobile": mobile,
    "mobile_verified_at": mobileVerifiedAt,
    "referral_code": referralCode,
    "referred_by_code": referredByCode,
    "membership_id": membershipId,
    "restaurant_logo": restaurantLogo,
    "restaurant_user_name": restaurantUserName,
    "password": password,
    "status": status,
    "comment": comment,
    "iud_flag": iudFlag,
    "created_at": createdAt?.toIso8601String(),
    "created_by": createdBy,
    "updated_at": updatedAt?.toIso8601String(),
    "updated_by": updatedBy,
  };
}
