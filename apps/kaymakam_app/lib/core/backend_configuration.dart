/// Public client settings only. This does not initialize auth, change the local
/// learner identity, or grant paid access. Never accept server secrets here.
class BackendConfiguration {
  final String url;
  final String publishableKey;
  const BackendConfiguration({required this.url, required this.publishableKey});

  static const environment = BackendConfiguration(
    url: String.fromEnvironment('SUPABASE_URL'),
    publishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  bool get configured => url.isNotEmpty || publishableKey.isNotEmpty;

  void validate() {
    if (!RegExp(r'^https://[a-z0-9]{20}\.supabase\.co/?$').hasMatch(url)) {
      throw const FormatException(
        'Geçerli bir Supabase HTTPS proje adresi gerekli.',
      );
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.userInfo.isNotEmpty ||
        !RegExp(r'^[a-z0-9]{20}\.supabase\.co$').hasMatch(uri.host) ||
        uri.hasPort ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw const FormatException(
        'Geçerli bir Supabase HTTPS proje adresi gerekli.',
      );
    }
    if (!RegExp(r'^sb_publishable_[A-Za-z0-9_-]+$').hasMatch(publishableKey)) {
      throw const FormatException(
        'Yalnız publishable istemci anahtarı kullanılabilir.',
      );
    }
  }
}
