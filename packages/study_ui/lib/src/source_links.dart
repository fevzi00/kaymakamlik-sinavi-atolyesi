/// Only public educational/institutional HTTPS links from item metadata.
/// Never launch local PDF paths, custom schemes or credential-bearing URLs.
List<Uri> sourceLinks(String? location) =>
    RegExp(r'https://[^\s<>"“”]+')
        .allMatches(location ?? '')
        .map((match) => Uri.tryParse(match.group(0)!))
        .whereType<Uri>()
        .where(
          (uri) =>
              uri.scheme == 'https' &&
              uri.userInfo.isEmpty &&
              (!uri.hasPort || uri.port == 443) &&
              [
                'gov.tr',
                'bel.tr',
                'coe.int',
                'openstax.org',
                'archives.gov',
                'parliament.uk',
                'spl.com.tr',
                'borsaistanbul.com',
                'mkk.com.tr',
                'takasbank.com.tr',
              ].any((host) => uri.host == host || uri.host.endsWith('.$host')),
        )
        .toSet()
        .toList();
