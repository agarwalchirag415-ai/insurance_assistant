import 'package:url_launcher/url_launcher.dart';

class LaunchService {
  String _digits(String phone) => phone.replaceAll(RegExp(r'[^0-9+]'), '');

  Future<bool> call(String phone) =>
      launchUrl(Uri.parse('tel:${_digits(phone)}'));

  Future<bool> sms(String phone, {String? body}) {
    final uri = Uri(
      scheme: 'sms',
      path: _digits(phone),
      queryParameters: body == null ? null : {'body': body},
    );
    return launchUrl(uri);
  }

  Future<bool> whatsapp(String phone, {String? message}) {
    var p = _digits(phone);
    if (p.startsWith('+')) p = p.substring(1);
    final encoded =
        message == null ? '' : '?text=${Uri.encodeComponent(message)}';
    return launchUrl(
      Uri.parse('https://wa.me/$p$encoded'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<bool> email(String address, {String? subject, String? body}) {
    final query = {
      if (subject != null) 'subject': subject,
      if (body != null) 'body': body,
    };
    final qs = query.isEmpty
        ? ''
        : '?${query.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
    return launchUrl(Uri.parse('mailto:$address$qs'));
  }
}
