class UserAddress {
  final String id;
  final String fullAddress;
  final String area;
  final String city;
  final String pincode;
  final String label; // Home, Office, etc.

  UserAddress({
    required this.id,
    required this.fullAddress,
    required this.area,
    required this.city,
    required this.pincode,
    this.label = 'Home',
  });

  factory UserAddress.fromMap(Map<String, dynamic> data, String id) {
    return UserAddress(
      id: id,
      fullAddress: data['fullAddress'] ?? '',
      area: data['area'] ?? '',
      city: data['city'] ?? '',
      pincode: data['pincode'] ?? '',
      label: data['label'] ?? 'Home',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullAddress': fullAddress,
      'area': area,
      'city': city,
      'pincode': pincode,
      'label': label,
    };
  }

  @override
  String toString() => '$fullAddress, $area, $city - $pincode';
}
