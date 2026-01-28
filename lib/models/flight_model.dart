class Flight {
  final String id;
  final String airlineName;
  final String originCode;
  final String destCode;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final int stops;
  final int price;
  final int seatsAvailable;

  Flight({
    required this.id,
    required this.airlineName,
    required this.originCode,
    required this.destCode,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.stops,
    required this.price,
    required this.seatsAvailable,
  });

  factory Flight.fromJson(Map<String, dynamic> json) {
    return Flight(
      id: json['id'] ?? '',
      // Accessing nested "airline" -> "name"
      airlineName: json['airline']['name'] ?? '', 
      // Accessing nested "origin" -> "code"
      originCode: json['origin']['code'] ?? '',
      // Accessing nested "destination" -> "code"
      destCode: json['destination']['code'] ?? '',
      // Accessing nested "departure" -> "time"
      departureTime: json['departure']['time'] ?? '',
      arrivalTime: json['arrival']['time'] ?? '',
      duration: json['duration'] ?? '',
      stops: json['stops'] ?? 0,
      // Accessing nested "price" -> "total"
      price: json['price']['total'] ?? 0, 
      // Accessing nested "seats" -> "available"
      seatsAvailable: json['seats']['available'] ?? 0,
    );
  }
}

class SearchCriteria {
  final String origin;
  final String destination;
  final String date;
  final int passengers;
  final String cabinClass;

  SearchCriteria({
    required this.origin,
    required this.destination,
    required this.date,
    required this.passengers,
    required this.cabinClass,
  });

  Map<String, dynamic> toJson() => {
    'origin': origin,
    'destination': destination,
    'date': date,
    'passengers': passengers,
    'cabinClass': cabinClass,
  };

  factory SearchCriteria.fromJson(Map<String, dynamic> json) {
    return SearchCriteria(
      // The ?? '' ensures that if the key is missing or null, it becomes an empty string
      origin: json['origin']?.toString() ?? '',
      destination: json['destination']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      // For int, we check if it's null and default to 1
      passengers: json['passengers'] as int? ?? 1,
      cabinClass: json['cabinClass']?.toString() ?? 'Economy',
    );
  }
}