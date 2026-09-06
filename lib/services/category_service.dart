import 'package:flutter/material.dart';

class ServiceCategory {
  final String label;
  final IconData icon;

  ServiceCategory({required this.label, required this.icon});
}

class CategoryService {
  static List<ServiceCategory> get categories => [
        ServiceCategory(label: 'Full-Time Maid', icon: Icons.home),
        ServiceCategory(label: 'Part-Time Maid', icon: Icons.access_time),
        ServiceCategory(label: 'Cleaning', icon: Icons.cleaning_services),
        ServiceCategory(label: 'Cooking', icon: Icons.restaurant),
        ServiceCategory(label: 'Baby Care', icon: Icons.child_care),
        ServiceCategory(label: 'Elderly Care', icon: Icons.elderly),
        ServiceCategory(label: 'Patient Care', icon: Icons.medical_services),
        ServiceCategory(label: 'Housekeeping', icon: Icons.house),
      ];
}
