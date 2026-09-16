sealed class RemoteConfigException implements Exception {
  final String message;
  const RemoteConfigException(this.message);

  @override
  String toString() => 'RemoteConfigException: $message';
}

class RemoteConfigInitializationException extends RemoteConfigException {
  const RemoteConfigInitializationException(super.message);
}

class RemoteConfigFetchException extends RemoteConfigException {
  const RemoteConfigFetchException(super.message);
}

class RemoteConfigParseException extends RemoteConfigException {
  const RemoteConfigParseException(super.message);
}
