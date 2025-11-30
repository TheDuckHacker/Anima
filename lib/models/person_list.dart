class PersonList {
  final int id;
  final String fullName;
  final String email;
  final DateTime? dateJoined;

  PersonList({
    required this.id,
    required this.fullName,
    required this.email,
    this.dateJoined,
  });

  factory PersonList.fromJson(Map<String, dynamic> json) {
    return PersonList(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      dateJoined: json['date_joined'] != null
          ? DateTime.parse(json['date_joined'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      if (dateJoined != null) 'date_joined': dateJoined?.toIso8601String(),
    };
  }
}

