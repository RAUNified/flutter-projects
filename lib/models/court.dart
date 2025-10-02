class Court {
  final int courtId;
  final String name;
  final String? surface;
  final int? capacity;
  final double pricePerHour;
  final String? location;
  final String? address;
  final int? ownerId;
  final List<String>? amenities;
  final String status; // ACTIVE, MAINTENANCE, INACTIVE
  final double? rating;
  final Map<String, String>? operatingHours;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Court({
    required this.courtId,
    required this.name,
    this.surface,
    this.capacity,
    required this.pricePerHour,
    this.location,
    this.address,
    this.ownerId,
    this.amenities,
    this.status = 'ACTIVE',
    this.rating,
    this.operatingHours,
    this.createdAt,
    this.updatedAt,
  });

  factory Court.fromJson(Map<String, dynamic> json) {
    return Court(
      courtId: json['courtId'] ?? json['id'] ?? 0,
      name: json['name'] ?? '',
      surface: json['surface'],
      capacity: json['capacity'],
      pricePerHour: (json['pricePerHour'] as num?)?.toDouble() ?? 0.0,
      location: json['location'],
      address: json['address'],
      ownerId: json['ownerId'],
      amenities: json['amenities'] != null 
          ? List<String>.from(json['amenities'])
          : null,
      status: json['status'] ?? 'ACTIVE',
      rating: (json['rating'] as num?)?.toDouble(),
      operatingHours: json['operatingHours'] != null
          ? Map<String, String>.from(json['operatingHours'])
          : null,
      createdAt: json['createdAt'] != null 
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courtId': courtId,
      'name': name,
      'surface': surface,
      'capacity': capacity,
      'pricePerHour': pricePerHour,
      'location': location,
      'address': address,
      'ownerId': ownerId,
      'amenities': amenities,
      'status': status,
      'rating': rating,
      'operatingHours': operatingHours,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  bool get isAvailable => status.toUpperCase() == 'ACTIVE';
  bool get isInMaintenance => status.toUpperCase() == 'MAINTENANCE';
  bool get isPremium => pricePerHour > 200;

  String get displayLocation {
    if (location != null && address != null) {
      return '$location, $address';
    } else if (location != null) {
      return location!;
    } else if (address != null) {
      return address!;
    } else {
      return 'Location not specified';
    }
  }

  String get statusDisplay {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return 'Available';
      case 'MAINTENANCE':
        return 'Maintenance';
      case 'INACTIVE':
        return 'Unavailable';
      default:
        return status;
    }
  }
}
