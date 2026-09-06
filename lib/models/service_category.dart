import 'package:flutter/material.dart';

class ServiceCategory {
  final String id;
  final String label;
  final bool isActive;
  final int sortOrder;

  ServiceCategory({
    required this.id,
    required this.label,
    this.isActive = true,
    this.sortOrder = 0,
  });

  IconData get icon {
    switch (label) {
      case 'Full-Time Maid':
        return Icons.home_rounded;
      case 'Part-Time Maid':
        return Icons.access_time_rounded;
      case 'Daily Maid':
        return Icons.calendar_today_rounded;
      case 'Hourly Maid':
        return Icons.timer_outlined;
      case 'Live-In Maid':
        return Icons.bed_rounded;
      case 'Cleaning':
        return Icons.cleaning_services_rounded;
      case 'Cooking':
        return Icons.restaurant_rounded;
      case 'Washing Clothes':
        return Icons.local_laundry_service_rounded;
      case 'Utensil Cleaning':
        return Icons.flatware_rounded;
      case 'Baby Care':
        return Icons.child_care_rounded;
      case 'Elderly Care':
        return Icons.elderly_rounded;
      case 'Patient Care':
        return Icons.medical_services_rounded;
      case 'Housekeeping':
        return Icons.house_rounded;
      default:
        return Icons.category_rounded; // Constant fallback icon
    }
  }

  factory ServiceCategory.fromMap(Map<String, dynamic> data, String id) {
    return ServiceCategory(
      id: id,
      label: data['label'] ?? '',
      isActive: data['isActive'] ?? true,
      sortOrder: data['sortOrder'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'isActive': isActive,
      'sortOrder': sortOrder,
    };
  }
}
//