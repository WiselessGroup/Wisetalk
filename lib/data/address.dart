// Turning what people type into a server's address.

/// The address of a Wisetalk server from what someone typed:
/// `talk.example.com`, `https://example.com/talk/`, a link into its web
/// client, or `localhost:8080` while developing. Only https, except on this
/// computer. `null` if it can't be a server address.
Uri? parseServerAddress(String raw) {
  var text = raw.trim();
  if (text.isEmpty) return null;
  if (!text.contains('://')) {
    text =
        '${_isLocal(text.split(RegExp('[:/]')).first) ? 'http' : 'https'}://$text';
  }
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) return null;
  final secure = uri.scheme == 'https';
  if (!secure && !(uri.scheme == 'http' && _isLocal(uri.host))) return null;
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    pathSegments: _basePath(uri.pathSegments),
  );
}

/// What comes before the server's own routes in a pasted link.
List<String> _basePath(List<String> segments) {
  final path = segments.where((s) => s.isNotEmpty).toList();
  final route = path.lastIndexWhere(
    {'api', 'invite', 'channel', 'admin'}.contains,
  );
  return route < 0 ? path : path.sublist(0, route);
}

/// [path] on the server at [origin], under the path it lives at.
Uri serverUrl(Uri origin, String path, [Map<String, String>? query]) =>
    origin.replace(path: '${origin.path}$path', queryParameters: query);

bool _isLocal(String host) =>
    host == 'localhost' ||
    host == '127.0.0.1' ||
    host == '::1' ||
    host == '[::1]';

/// How an address is shown: without the https:// people didn't type.
String displayAddress(Uri origin) {
  final text = origin.toString();
  return origin.scheme == 'https' ? text.substring('https://'.length) : text;
}
