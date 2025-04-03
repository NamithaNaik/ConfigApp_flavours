class DataProviderException implements Exception {
  final String message;
  final dynamic cause;

  DataProviderException({required this.message, this.cause});

  @override
  String toString() => 'DataProviderException: $message${cause != null ? '\nCause: $cause' : ''}';
}