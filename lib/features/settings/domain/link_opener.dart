/// Opens web links outside the app.
abstract interface class LinkOpener {
  /// Opens [url] in an external app (the browser). Returns `false` when no
  /// app could open it; never throws.
  Future<bool> open(Uri url);
}
