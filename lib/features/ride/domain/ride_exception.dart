class RideException implements Exception {
  const RideException(this.message);

  final String message;

  @override
  String toString() => message;
}
