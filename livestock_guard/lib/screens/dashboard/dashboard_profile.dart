import 'package:flutter/material.dart';

// Information about the logged-in farmer and their farm.
class DashboardProfile {
  const DashboardProfile({
    required this.name,
    required this.email,
    required this.phone,
    this.farmName,
    this.farmLocation,
    this.farmType,
    this.farmPhoto,
    this.loaded = true,
  });

  final bool loaded;
  final String name;
  final String email;
  final String phone;
  final String? farmName;
  final String? farmLocation;
  final String? farmType;
  final ImageProvider? farmPhoto;

  bool get hasFarm => farmName != null && farmName!.isNotEmpty;
}
