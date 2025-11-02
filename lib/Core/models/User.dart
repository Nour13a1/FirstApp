// Create this file: Core/models/user.dart
class User {
  final int? id;
  final String? firstName;
  final String? lastName;
  final String email;
  final String? phone;
  final String? gender;
  final String? city;
  final String? birthdate;
  final String? profileImage;

  User({
    this.id,
    this.firstName,
    this.lastName,
    required this.email,
    this.phone,
    this.gender,
    this.city,
    this.birthdate,
    this.profileImage,
  });

  // Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['first_name'] ?? json['firstName'],
      lastName: json['last_name'] ?? json['lastName'],
      email: json['email'] ?? '',
      phone: json['phone'],
      gender: json['gender'],
      city: json['city'],
      birthdate: json['birthdate'] ?? json['birth_date'],
      profileImage: json['profile_image'] ?? json['image'],
    );
  }

  // Convert to JSON for API
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      'email': email,
      if (phone != null) 'phone': phone,
      if (gender != null) 'gender': gender,
      if (city != null) 'city': city,
      if (birthdate != null) 'birthdate': birthdate,
      if (profileImage != null) 'profile_image': profileImage,
    };
  }
}