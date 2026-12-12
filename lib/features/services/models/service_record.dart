enum ServiceAvailability {
  available,
  limited,
  unavailable,
}

extension ServiceAvailabilityLabel on ServiceAvailability {
  String get label {
    switch (this) {
      case ServiceAvailability.available:
        return 'Available';
      case ServiceAvailability.limited:
        return 'Limited capacity';
      case ServiceAvailability.unavailable:
        return 'Currently unavailable';
    }
  }
}

class ServiceRecord {
  const ServiceRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.providerName,
    required this.location,
    required this.eligibility,
    required this.availability,
    required this.maximumCapacity,
    required this.availableSlots,
    required this.isVerified,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String providerName;
  final String location;
  final String eligibility;
  final ServiceAvailability availability;
  final int maximumCapacity;
  final int availableSlots;
  final bool isVerified;

  ServiceRecord copyWith({
    String? name,
    String? category,
    String? description,
    String? providerName,
    String? location,
    String? eligibility,
    ServiceAvailability? availability,
    int? maximumCapacity,
    int? availableSlots,
    bool? isVerified,
  }) {
    return ServiceRecord(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      providerName: providerName ?? this.providerName,
      location: location ?? this.location,
      eligibility: eligibility ?? this.eligibility,
      availability: availability ?? this.availability,
      maximumCapacity: maximumCapacity ?? this.maximumCapacity,
      availableSlots: availableSlots ?? this.availableSlots,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
