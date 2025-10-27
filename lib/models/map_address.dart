import 'package:flutter/foundation.dart';

/// โครงสร้างข้อมูล (Entity) สำหรับที่อยู่
class MapAddress {
  final int? id;
  final String houseNumber;
  final String subDistrict;
  final String district;
  final String province;
  final String postalCode;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  // 🆕 ฟิลด์ทางเลือก (ไม่บังคับกรอก)
  final String? moo; // หมู่
  final String? road; // ถนน

  // หมายเหตุ: ถ้าคุณยังมี latitude/longitude อยู่ด้วย ปล่อยไว้ได้ (nullable)
  final double? latitude;
  final double? longitude;

  MapAddress({
    this.id,
    required this.houseNumber,
    required this.subDistrict,
    required this.district,
    required this.province,
    required this.postalCode,
    this.isFavorite = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.moo,
    this.road,
    this.latitude,
    this.longitude,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  MapAddress copyWith({
    int? id,
    String? houseNumber,
    String? subDistrict,
    String? district,
    String? province,
    String? postalCode,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? moo,
    String? road,
    double? latitude,
    double? longitude,
  }) {
    return MapAddress(
      id: id ?? this.id,
      houseNumber: houseNumber ?? this.houseNumber,
      subDistrict: subDistrict ?? this.subDistrict,
      district: district ?? this.district,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      moo: moo ?? this.moo,
      road: road ?? this.road,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory MapAddress.fromMap(Map<String, dynamic> map) {
    double? toDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    return MapAddress(
      id: map['id'] as int?,
      houseNumber: map['houseNumber'] as String,
      subDistrict: map['subDistrict'] as String,
      district: map['district'] as String,
      province: map['province'] as String,
      postalCode: map['postalCode'] as String,
      isFavorite: (map['isFavorite'] ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
      moo: map['moo'] as String?, // 🆕
      road: map['road'] as String?, // 🆕
      latitude: toDouble(map['latitude']),
      longitude: toDouble(map['longitude']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'houseNumber': houseNumber,
      'subDistrict': subDistrict,
      'district': district,
      'province': province,
      'postalCode': postalCode,
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'moo': moo, // 🆕 อนุญาตให้เป็น null
      'road': road, // 🆕 อนุญาตให้เป็น null
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
