class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Eroare la comunicarea cu serverul.']);

  @override
  String toString() => message;
}