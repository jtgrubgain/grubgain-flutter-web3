// To parse this JSON data, do
//
//     final verifyOtpModel = verifyOtpModelFromJson(jsonString);

import 'dart:convert';

VerifyOtpModel verifyOtpModelFromJson(String str) => VerifyOtpModel.fromJson(json.decode(str));

String verifyOtpModelToJson(VerifyOtpModel data) => json.encode(data.toJson());

class VerifyOtpModel {
  final int? status;
  final String? message;
  final String? token;
  final User? user;
  final int? isExists;

  VerifyOtpModel({this.status, this.message, this.token, this.user, this.isExists});

  factory VerifyOtpModel.fromJson(Map<String, dynamic> json) => VerifyOtpModel(
    status: json["status"],
    message: json["message"],
    token: json["token"],
    user: json["user"] == null ? null : User.fromJson(json["user"]),
    isExists: json["is_exists"],
  );

  Map<String, dynamic> toJson() => {"status": status, "message": message, "token": token, "user": user?.toJson(), "is_exists": isExists};
}

class User {
  final int? id;
  final String? customerName;
  final String? address;
  final String? state;
  final dynamic district;
  final String? city;
  final dynamic postalCode;
  final String? country;
  final String? email;
  final dynamic emailVerifiedAt;
  final String? mobile;
  final dynamic mobileVerifiedAt;
  final dynamic googleId;
  final dynamic referralCode;
  final dynamic languagePref;
  final dynamic photo;
  final dynamic membershipId;
  final dynamic membershipStartDate;
  final dynamic membershipEndDate;
  final dynamic otpExpiresAt;
  final dynamic iudFlag;
  final DateTime? createdAt;
  final dynamic createdBy;
  final DateTime? updatedAt;
  final dynamic updatedBy;

  User({
    this.id,
    this.customerName,
    this.address,
    this.state,
    this.district,
    this.city,
    this.postalCode,
    this.country,
    this.email,
    this.emailVerifiedAt,
    this.mobile,
    this.mobileVerifiedAt,
    this.googleId,
    this.referralCode,
    this.languagePref,
    this.photo,
    this.membershipId,
    this.membershipStartDate,
    this.membershipEndDate,
    this.otpExpiresAt,
    this.iudFlag,
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"],
    customerName: json["customer_name"],
    address: json["address"],
    state: json["state"],
    district: json["district"],
    city: json["city"],
    postalCode: json["postal_code"],
    country: json["country"],
    email: json["email"],
    emailVerifiedAt: json["email_verified_at"],
    mobile: json["mobile"],
    mobileVerifiedAt: json["mobile_verified_at"],
    googleId: json["google_id"],
    referralCode: json["referral_code"],
    languagePref: json["language_pref"],
    photo: json["photo"],
    membershipId: json["membership_id"],
    membershipStartDate: json["membership_start_date"],
    membershipEndDate: json["membership_end_date"],
    otpExpiresAt: json["otp_expires_at"],
    iudFlag: json["iud_flag"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    createdBy: json["created_by"],
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    updatedBy: json["updated_by"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "customer_name": customerName,
    "address": address,
    "state": state,
    "district": district,
    "city": city,
    "postal_code": postalCode,
    "country": country,
    "email": email,
    "email_verified_at": emailVerifiedAt,
    "mobile": mobile,
    "mobile_verified_at": mobileVerifiedAt,
    "google_id": googleId,
    "referral_code": referralCode,
    "language_pref": languagePref,
    "photo": photo,
    "membership_id": membershipId,
    "membership_start_date": membershipStartDate,
    "membership_end_date": membershipEndDate,
    "otp_expires_at": otpExpiresAt,
    "iud_flag": iudFlag,
    "created_at": createdAt?.toIso8601String(),
    "created_by": createdBy,
    "updated_at": updatedAt?.toIso8601String(),
    "updated_by": updatedBy,
  };
}
