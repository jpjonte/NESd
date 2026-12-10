class NesdException(final String message, {final Exception? previous})
    implements Exception {
  @override
  String toString() => message;
}
