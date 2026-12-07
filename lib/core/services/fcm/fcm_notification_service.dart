import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:jose/jose.dart';
import 'fcm_config.dart';

class FcmSendResult {
  final int successCount;
  final int failureCount;
  final String? lastError;

  const FcmSendResult({
    required this.successCount,
    required this.failureCount,
    this.lastError,
  });

  bool get hasSuccess => successCount > 0;
  int get total => successCount + failureCount;
}

/// FCM HTTP v1 sender using the REVOI Firebase service account.
/// Imperative — no reactive GetX state.
class FcmNotificationService {
  static const String _tokenUri = 'https://oauth2.googleapis.com/token';
  static const String _fcmScope =
      'https://www.googleapis.com/auth/firebase.messaging';

  String? _cachedAccessToken;
  DateTime? _tokenExpiry;

  Future<String> _getAccessToken() async {
    if (!FcmConfig.isConfigured) {
      throw StateError('FCM is not configured (missing private key).');
    }

    if (_cachedAccessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(
          _tokenExpiry!.subtract(const Duration(minutes: 5)),
        )) {
      return _cachedAccessToken!;
    }

    final now = DateTime.now();
    final expiry = now.add(const Duration(hours: 1));

    final claims = JsonWebTokenClaims.fromJson({
      'iss': FcmConfig.clientEmail,
      'sub': FcmConfig.clientEmail,
      'aud': _tokenUri,
      'iat': (now.millisecondsSinceEpoch / 1000).floor(),
      'exp': (expiry.millisecondsSinceEpoch / 1000).floor(),
      'scope': _fcmScope,
    });

    final builder = JsonWebSignatureBuilder()
      ..jsonContent = claims.toJson()
      ..addRecipient(
        JsonWebKey.fromPem(
          FcmConfig.privateKey,
          keyId: FcmConfig.privateKeyId.trim(),
        ),
        algorithm: 'RS256',
      );

    final jwt = builder.build().toCompactSerialization();

    final response = await http.post(
      Uri.parse(_tokenUri),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        'assertion': jwt,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to get FCM access token: ${response.body}');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    _cachedAccessToken = data['access_token'] as String?;
    _tokenExpiry = expiry;
    if (_cachedAccessToken == null || _cachedAccessToken!.isEmpty) {
      throw Exception('FCM access token missing in OAuth response');
    }
    return _cachedAccessToken!;
  }

  Future<bool> sendToToken({
    required String token,
    required String title,
    required String body,
    Map<String, String>? data,
    String? imageUrl,
    bool highPriority = true,
  }) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return false;
    if (!FcmConfig.isConfigured) return false;

    try {
      final accessToken = await _getAccessToken();
      const url =
          'https://fcm.googleapis.com/v1/projects/${FcmConfig.projectId}/messages:send';

      final message = {
        'message': {
          'token': trimmed,
          'notification': {
            'title': title,
            'body': body,
            if (imageUrl != null && imageUrl.isNotEmpty) 'image': imageUrl,
          },
          if (data != null && data.isNotEmpty) 'data': data,
          'android': {
            'priority': highPriority ? 'high' : 'normal',
            'notification': {
              'sound': 'default',
              'click_action': 'FLUTTER_NOTIFICATION_CLICK',
            },
          },
          'apns': {
            'payload': {
              'aps': {
                'sound': 'default',
                'badge': 1,
              },
            },
          },
        },
      };

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: json.encode(message),
      );

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<FcmSendResult> sendToTokens({
    required List<String> tokens,
    required String title,
    required String body,
    Map<String, String>? data,
    String? imageUrl,
  }) async {
    final unique = tokens
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList();

    if (unique.isEmpty) {
      return const FcmSendResult(
        successCount: 0,
        failureCount: 0,
        lastError: 'no_device_tokens',
      );
    }

    var success = 0;
    var failure = 0;
    String? lastError;

    // Bound concurrency to avoid hammering FCM.
    const batchSize = 8;
    for (var i = 0; i < unique.length; i += batchSize) {
      final chunk = unique.sublist(
        i,
        i + batchSize > unique.length ? unique.length : i + batchSize,
      );
      final results = await Future.wait(
        chunk.map(
          (token) => sendToToken(
            token: token,
            title: title,
            body: body,
            data: data,
            imageUrl: imageUrl,
          ),
        ),
      );
      for (final ok in results) {
        if (ok) {
          success++;
        } else {
          failure++;
          lastError = 'fcm_send_failed';
        }
      }
    }

    return FcmSendResult(
      successCount: success,
      failureCount: failure,
      lastError: failure > 0 ? lastError : null,
    );
  }
}
