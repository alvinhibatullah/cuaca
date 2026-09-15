class SavedLocation {
  final String id;
  final String name;
  final double lat;
  final double lon;
  final bool isPrimary;
  final int order;
  final DateTime updatedAt;

  const SavedLocation({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.isPrimary = false,
    required this.order,
    required this.updatedAt,
  });

  SavedLocation copyWith({
    String? id,
    String? name,
    double? lat,
    double? lon,
    bool? isPrimary,
    int? order,
    DateTime? updatedAt,
  }) {
    return SavedLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      isPrimary: isPrimary ?? this.isPrimary,
      order: order ?? this.order,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lat': lat,
      'lon': lon,
      'isPrimary': isPrimary,
      'order': order,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory SavedLocation.fromJson(Map<String, dynamic> json) {
    return SavedLocation(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Location',
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      isPrimary: json['isPrimary'] as bool? ?? false,
      order: (json['order'] as num? ?? 0).toInt(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['updatedAt'] as num? ?? DateTime.now().millisecondsSinceEpoch).toInt(),
      ),
    );
  }
}
