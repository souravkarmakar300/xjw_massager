class AppConstants {
  static String get baseUrl {
    return 'https://www.xjwmobilemassage.com.au/app/api.php?apicall=';
  }

  static String getImageUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    if (path.startsWith('/')) path = path.substring(1);
    return 'https://www.xjwmobilemassage.com.au/app/$path';
  }
}
