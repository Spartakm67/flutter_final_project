import 'dart:convert';
import 'package:crypto/crypto.dart';

class LiqPayService {
  final String publicKey = 'sandbox_i50051168586';
  final String privateKey = 'sandbox_2nXCkxMfwfjpOTh...';

  String _base64Encode(String input) {
    return base64Encode(utf8.encode(input));
  }

  String getData(Map<String, dynamic> params) {
    final jsonStr = json.encode(params);
    return _base64Encode(jsonStr);
  }

  String getSignature(String data) {
    final signStr = privateKey + data + privateKey;
    final bytes = utf8.encode(signStr);
    final digest = sha1.convert(bytes);
    return base64Encode(digest.bytes);
  }

  String buildHtmlForm(String data, String signature) {
    return '''
   <!DOCTYPE html>
    <html lang="uk">
      <head>
      <meta charset="UTF-8">
      <title>LiqPay Checkout</title>
      </head>
      <body>
        <form method="POST" action="https://www.liqpay.ua/api/3/checkout" accept-charset="utf-8">
          <input type="hidden" name="data" value="$data" />
          <input type="hidden" name="signature" value="$signature" />
          <input type="submit" value="Оплатити" />
        </form>
        <script>
          document.forms[0].submit();
        </script>
      </body>
    </html>
    ''';
  }
}
