
class Contact {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String image;

  const Contact({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.image,
  });

  String get fullName => '$firstName $lastName';
}
