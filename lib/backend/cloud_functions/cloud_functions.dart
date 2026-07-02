import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:http/http.dart' as http;
import '../../flutter_flow/flutter_flow_util.dart';

Future<void> _cloudCallQueue = Future<void>.value();

Future<T> _runCloudCallSerialized<T>(Future<T> Function() action) {
  final completer = Completer<T>();
  _cloudCallQueue = _cloudCallQueue.then((_) async {
    try {
      final result = await action();
      if (!completer.isCompleted) completer.complete(result);
    } catch (e, st) {
      if (!completer.isCompleted) completer.completeError(e, st);
    }
  });
  return completer.future;
}

Future<Map<String, dynamic>> makeCloudCall(
  String callName,
  Map<String, dynamic> input,
) async {
  return _runCloudCallSerialized(() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS TestFlight workaround:
      // avoid the native HTTPSCallable.call path entirely because it can crash
      // with swift::swift_Concurrency_fatalError on some runtime combinations.
      return _makeCloudCallViaHttp(callName, input);
    }

    try {
      final response = await FirebaseFunctions.instance
          .httpsCallable(
            callName,
            options: HttpsCallableOptions(
              timeout: const Duration(seconds: 45),
            ),
          )
          .call(input);
      return response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : {};
    } on FirebaseFunctionsException catch (e) {
      appLog(
        'Cloud call error!\n ${callName}'
        'Code: ${e.code}\n'
        'Details: ${e.details}\n'
        'Message: ${e.message}',
      );
      return {
        'success': false,
        'error': e.message ?? 'Cloud Function error',
        'code': e.code,
        'details': e.details?.toString(),
      };
    } catch (e) {
      appLog('Cloud call error:${callName} $e');
      return {
        'success': false,
        'error': e.toString(),
        'code': 'unknown',
      };
    }
  });
}

Future<Map<String, dynamic>> _makeCloudCallViaHttp(
  String callName,
  Map<String, dynamic> input,
) async {
  try {
    final projectId = Firebase.app().options.projectId;
    if (projectId.trim().isEmpty) {
      return {
        'success': false,
        'error': 'Project ID ausente para chamada HTTP de Cloud Function.',
        'code': 'http_fallback_failed',
      };
    }

    final uri = Uri.parse(
      'https://us-central1-$projectId.cloudfunctions.net/$callName',
    );

    final user = FirebaseAuth.instance.currentUser;
    final idToken = await user?.getIdToken();

    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if ((idToken ?? '').trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${idToken!.trim()}';
    }

    final response = await http
        .post(
          uri,
          headers: headers,
          body: jsonEncode({'data': input}),
        )
        .timeout(const Duration(seconds: 45));

    final responseBody = response.body.trim();
    final contentType = response.headers['content-type'] ?? '';
    final looksLikeJson = contentType.contains('application/json') ||
        responseBody.startsWith('{') ||
        responseBody.startsWith('[');
    final looksLikeHtml = responseBody.startsWith('<!DOCTYPE html') ||
        responseBody.startsWith('<html') ||
        responseBody.startsWith('<HTML');

    Map<String, dynamic> decoded = {};
    if (responseBody.isNotEmpty && looksLikeJson) {
      try {
        final body = jsonDecode(responseBody);
        if (body is Map) {
          decoded = Map<String, dynamic>.from(body);
        }
      } catch (_) {
        // Keep decoded empty and fall through to the generic error mapping below.
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final result = decoded['result'] ?? decoded['data'] ?? decoded;
      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }
      return {
        'success': true,
        'result': result,
      };
    }

    if (response.statusCode == 404 || looksLikeHtml) {
      return {
        'success': false,
        'error': 'Cloud Function $callName não encontrada.',
        'code': 'not-found',
        'details': 'statusCode=${response.statusCode}',
      };
    }

    final errorMap = decoded['error'];
    final message = errorMap is Map
        ? (errorMap['message']?.toString() ?? 'HTTP callable error')
        : 'HTTP callable error';
    final code = errorMap is Map
        ? (errorMap['status']?.toString().toLowerCase() ?? 'http_error')
        : 'http_error';

    return {
      'success': false,
      'error': message,
      'code': code,
      'details': 'statusCode=${response.statusCode}',
    };
  } catch (e) {
    appLog('Cloud call HTTP fallback error: $callName $e');
    return {
      'success': false,
      'error': e.toString(),
      'code': 'http_fallback_failed',
    };
  }
}
