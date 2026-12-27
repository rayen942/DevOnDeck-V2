import 'dart:convert';

/// Lit la charge utile (payload) d'un JWT, sans vérifier la signature
/// (le serveur s'en charge). Renvoie null si le jeton est mal formé.
Map<String, dynamic>? decodeJwtPayload(String token) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    final decoded = jsonDecode(json);
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  }
}

/// Date d'expiration (`exp`) du jeton, ou null si absente / illisible.
DateTime? jwtExpiry(String token) {
  final exp = decodeJwtPayload(token)?['exp'];
  if (exp is num) {
    return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
  }
  return null;
}
