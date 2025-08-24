class ServiceModel {
  final String id;
  final String name;
  final String description;
  final int duration; // in minutes
  final double price;
  final List<String> timeslots; // e.g. ["09:00-10:00", "14:00-15:00"]
  final String status; // pending, available, not_available, complete
  final String createdBy;

  ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.price,
    required this.timeslots,
    required this.status,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "description": description,
      "duration": duration,
      "price": price,
      "timeslots": timeslots,
      "status": status,
      "createdBy": createdBy,
    };
  }

  factory ServiceModel.fromMap(String id, Map<String, dynamic> data) {
    return ServiceModel(
      id: id,
      name: data["name"],
      description: data["description"],
      duration: data["duration"],
      price: (data["price"] as num).toDouble(),
      timeslots: List<String>.from(data["timeslots"] ?? []),
      status: data["status"],
      createdBy: data["createdBy"],
    );
  }
}
