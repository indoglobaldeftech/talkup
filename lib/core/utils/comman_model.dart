class LocationModel {
  double? lat;
  double? long;
  String? name;
  String? state;
  String? country;
  String? locality;

  // Constructor
  LocationModel({
    this.lat,
    this.long,
    this.name,
    this.country,
    this.locality,
    this.state,
  });

  // fromJson factory method to create an instance from a JSON object
  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      lat: json['lat']?.toDouble(),
      long: json['long']?.toDouble(),
      name: json['name'],
      state: json['state'],
      country: json['country'],
      locality: json['locality'],
    );
  }

  // toJson method to convert the instance to a JSON object
  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'long': long,
      'name': name,
      'state': state,
      'country': country,
      'locality': locality,
    };
  }
}
