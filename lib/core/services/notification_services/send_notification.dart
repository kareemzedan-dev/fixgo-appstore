import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> sendNotification({
  required String token,
  required String title,
  required String body,
  String type = 'manual',
  String? otherUserId,
  String? chatId,
  String? offerId,
}) async {
  final url = Uri.parse("https://sendnotification-ggdgneamuq-uc.a.run.app");

  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "token": token,
      "title": title,
      "body": body,
      "type": type,
      "otherUserId": otherUserId,
      "chatId": chatId,
      "offerId": offerId,
    }),
  );

  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw Exception('Notification request failed: ${response.statusCode}');
  }
}
