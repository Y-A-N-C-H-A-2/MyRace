import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/api_client.dart';

/// Snapchat Bitmoji linking via the backend's Snap Kit OAuth endpoints
/// (see docs/API_CONTRACT.md "Snapchat Bitmoji").
///
/// [connect] runs the whole flow: fetch the authorize URL, open it in the
/// system browser, wait for Snapchat to bounce back to the
/// `myrace://snapchat-callback` deep link, then hand the code to the backend
/// (which holds the client secret) and return the new Bitmoji URL.
class SnapchatRepository {
  SnapchatRepository(this._client, {AppLinks? appLinks})
      : _appLinks = appLinks ?? AppLinks();

  final ApiClient _client;
  final AppLinks _appLinks;

  static const _callbackHost = 'snapchat-callback';
  static const _timeout = Duration(minutes: 5);

  Future<String> connect() async {
    final auth = await _fetchAuthorizeUrl();

    // Start listening *before* leaving the app so a fast redirect can't race us.
    final callback = _appLinks.uriLinkStream
        .firstWhere((uri) => uri.host == _callbackHost || uri.path.contains(_callbackHost))
        .timeout(_timeout,
            onTimeout: () => throw const ApiException(
                code: 'SNAPCHAT_TIMED_OUT',
                message: 'Snapchat login timed out — try again'));

    final opened = await launchUrl(Uri.parse(auth.url),
        mode: LaunchMode.externalApplication);
    if (!opened) {
      throw const ApiException(
          code: 'BROWSER_UNAVAILABLE', message: 'Could not open the browser');
    }

    final uri = await callback;
    final code = uri.queryParameters['code'];
    final state = uri.queryParameters['state'] ?? auth.state;
    if (code == null || code.isEmpty) {
      throw const ApiException(
          code: 'SNAPCHAT_DENIED',
          message: 'Snapchat login was cancelled or denied');
    }
    return _exchange(code: code, state: state);
  }

  Future<({String url, String state})> _fetchAuthorizeUrl() async {
    try {
      final response =
          await _client.dio.get('/integrations/snapchat/authorize-url');
      final data = response.data as Map<String, dynamic>;
      return (url: data['url'] as String, state: data['state'] as String);
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<String> _exchange({required String code, required String state}) async {
    try {
      final response = await _client.dio.post(
        '/integrations/snapchat/connect',
        data: {'code': code, 'state': state},
      );
      final data = response.data as Map<String, dynamic>;
      return data['bitmojiAvatarUrl'] as String;
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<void> disconnect() async {
    try {
      await _client.dio.delete('/integrations/snapchat');
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }
}
