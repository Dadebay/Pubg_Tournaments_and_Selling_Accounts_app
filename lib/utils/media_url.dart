import '../views/constants/constants.dart';

/// Normalizes the relative paths and legacy host returned by the media API.
String mediaUrl(String? value) {
  final path = (value ?? '').trim();
  if (path.isEmpty || path == 'null') {
    return '';
  }
  final url = path.startsWith('http')
      ? path
      : '$serverURL${path.startsWith('/') ? '' : '/'}$path';
  return url.replaceAll('http://216.250.11.240', 'http://ucdayy.com.tm');
}
