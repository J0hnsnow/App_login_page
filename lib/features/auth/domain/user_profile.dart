class UserProfile {
  const UserProfile({
    required this.name,
    required this.phone,
    required this.nationalId,
    required this.saccoName,
    required this.saccoRegistrationNumber,
  });

  final String name;
  final String phone;
  final String nationalId;
  final String saccoName;
  final String saccoRegistrationNumber;

  Map<String, Object> toMap() {
    return {
      'name': name,
      'phone': phone,
      'nationalId': nationalId,
      'saccoName': saccoName,
      'saccoRegistrationNumber': saccoRegistrationNumber,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
