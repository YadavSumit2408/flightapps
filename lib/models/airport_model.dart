class Airport {
  final String code;
  final String name;
  final String city;
  final String country;

  Airport({
    required this.code,
    required this.name,
    required this.city,
    required this.country,
  });

  // Factory for JSON Deserialization
  factory Airport.fromJson(Map<String, dynamic> json) {
    return Airport(
      code: json['code'] ?? '',
      name: json['name'] ?? 'Unknown Airport',
      city: json['city'] ?? '',
      country: json['country'] ?? '',
    );
  }

  // For Autocomplete Filtering
  bool matches(String query) {
    final q = query.toLowerCase();
    return code.toLowerCase().contains(q) || 
           city.toLowerCase().contains(q) || 
           name.toLowerCase().contains(q);
  }
}