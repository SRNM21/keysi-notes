import 'package:url_launcher/url_launcher.dart';

typedef UrlLauncherCallback = Future<bool> Function(Uri uri);

class ExternalUrlLauncher {
  const ExternalUrlLauncher._();

  static Future<bool> openInBrowser(
    String url, {
    UrlLauncherCallback? launcher,
  }) async {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      return false;
    }

    try {
      final UrlLauncherCallback resolvedLauncher = launcher ?? _launchExternal;
      return await resolvedLauncher(uri);
    } on Object {
      return false;
    }
  }

  static Future<bool> _launchExternal(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
