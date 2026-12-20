import 'package:roadik/core/utils/media_url_resolver.dart';

class UserModel {
  final int? id;
  final String? publicId;
  final String email;
  final String name;
  final String phone;
  final String? phoneCountryIso2;
  final String? password;
  final String role;
  final String? token;
  final String? emailVerifiedAt;
  final String? phoneVerifiedAt;
  final bool? isActive;
  final String? governorate;
  final String? state;
  final String? district;
  final String? street;
  final String? buildingNo;
  final String? apartmentNo;
  final String? details;
  final String? image;
  final bool hasBusinessProfile;
  final Map<String, dynamic>? preferences;
  final List<dynamic>? shops;

  const UserModel({
    this.id,
    this.publicId,
    required this.email,
    required this.name,
    required this.phone,
    this.phoneCountryIso2,
    this.password,
    required this.role,
    this.token,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    this.isActive,
    this.governorate,
    this.state,
    this.district,
    this.street,
    this.buildingNo,
    this.apartmentNo,
    this.details,
    this.image,
    this.hasBusinessProfile = false,
    this.preferences,
    this.shops,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawAvatar =
        _nonEmptyString(json['avatar']) ??
        _nonEmptyString(json['image']) ??
        _nonEmptyString(json['avatar_url']) ??
        _nonEmptyString(json['profile_photo_url']);
    final avatar = MediaUrlResolver.resolve(rawAvatar);
    return UserModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      publicId: json['public_id']?.toString(),
      email: json['email']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      phoneCountryIso2: json['phone_country_iso2']?.toString(),
      password: json['password'],
      role: json['type']?.toString() ?? json['role']?.toString() ?? 'user',
      token: json['token']?.toString(),
      emailVerifiedAt: json['email_verified_at']?.toString(),
      phoneVerifiedAt: json['phone_verified_at']?.toString(),
      isActive: json['is_active'] is int
          ? json['is_active'] == 1
          : json['is_active'],
      governorate: json['governorate']?.toString(),
      state: json['state']?.toString() ?? json['city']?.toString(),
      district: json['district']?.toString() ?? json['area']?.toString(),
      street: json['street']?.toString(),
      buildingNo: json['building_no']?.toString(),
      apartmentNo: json['apartment_no']?.toString(),
      details: json['details']?.toString() ?? json['address']?.toString(),
      image: avatar,
      hasBusinessProfile:
          json['has_business_profile'] == true ||
          json['has_business_profile'] == 1 ||
          json['has_business_profile']?.toString().toLowerCase() == 'true',
      preferences: json['preferences'] is Map
          ? Map<String, dynamic>.from(json['preferences'] as Map)
          : null,
      shops: json['shops'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'public_id': publicId,
      'email': email,
      'name': name,
      'phone': phone,
      'phone_country_iso2': phoneCountryIso2,
      'password': password,
      'role': role,
      'token': token,
      'email_verified_at': emailVerifiedAt,
      'phone_verified_at': phoneVerifiedAt,
      'is_active': isActive,
      'governorate': governorate,
      'state': state,
      'district': district,
      'street': street,
      'building_no': buildingNo,
      'apartment_no': apartmentNo,
      'details': details,
      'image': image,
      'has_business_profile': hasBusinessProfile,
      'preferences': preferences,
      'shops': shops,
    };
  }

  UserModel copyWith({
    int? id,
    String? publicId,
    String? email,
    String? name,
    String? phone,
    String? phoneCountryIso2,
    String? password,
    String? role,
    String? token,
    String? emailVerifiedAt,
    String? phoneVerifiedAt,
    bool? isActive,
    String? governorate,
    String? state,
    String? district,
    String? street,
    String? buildingNo,
    String? apartmentNo,
    String? details,
    String? image,
    bool? hasBusinessProfile,
    Map<String, dynamic>? preferences,
    List<dynamic>? shops,
  }) {
    return UserModel(
      id: id ?? this.id,
      publicId: publicId ?? this.publicId,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      phoneCountryIso2: phoneCountryIso2 ?? this.phoneCountryIso2,
      password: password ?? this.password,
      role: role ?? this.role,
      token: token ?? this.token,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      phoneVerifiedAt: phoneVerifiedAt ?? this.phoneVerifiedAt,
      isActive: isActive ?? this.isActive,
      governorate: governorate ?? this.governorate,
      state: state ?? this.state,
      district: district ?? this.district,
      street: street ?? this.street,
      buildingNo: buildingNo ?? this.buildingNo,
      apartmentNo: apartmentNo ?? this.apartmentNo,
      details: details ?? this.details,
      image: image ?? this.image,
      hasBusinessProfile: hasBusinessProfile ?? this.hasBusinessProfile,
      preferences: preferences ?? this.preferences,
      shops: shops ?? this.shops,
    );
  }

  static String? _nonEmptyString(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
