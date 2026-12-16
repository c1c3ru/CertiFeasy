import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

/// Por que um envio falhou, para dizer ao usuário o que fazer.
enum EmailFailureKind {
  /// Endereço do destinatário errado (erro de digitação na planilha).
  invalidAddress,

  /// Código de acesso/login recusado ou servidor sem configuração: os
  /// próximos envios também falhariam.
  unauthorized,

  /// Problema técnico (internet, Gmail, servidor): tentar de novo mais tarde.
  technical,

  /// O servidor recusou o conteúdo (assunto, mensagem ou anexo).
  rejectedContent,
}

/// Resultado de um envio: [error] é nulo quando o e-mail foi aceito.
class EmailSendResult {
  final String? error;
  final EmailFailureKind? kind;

  const EmailSendResult({this.error, this.kind});

  bool get success => error == null;

  /// Verdadeiro quando o servidor recusou o código de acesso ou a conta do
  /// Google (não adianta continuar o lote).
  bool get unauthorized => kind == EmailFailureKind.unauthorized;
}

class EmailService {
  /// Tempo máximo de espera por resposta do servidor em cada envio.
  static const timeout = Duration(seconds: 60);

  /// Fora da Web (Android/iOS/desktop) não existe origem de página para
  /// resolver uma URL relativa: '/api/email' falha sem host. Na Web, mantém
  /// relativa para funcionar em qualquer domínio onde o app for hospedado.
  static const _productionApiBase = 'https://certifeasy.vercel.app';
  static Uri _apiUri(String path) =>
      kIsWeb ? Uri.parse(path) : Uri.parse('$_productionApiBase$path');

  static Future<EmailSendResult> sendEmailWithAttachment({
    required String accessCode,
    required String replyTo,
    required String toEmail,
    required String subject,
    required String textBody,
    required String attachmentName,
    required Uint8List attachmentBytes,
    http.Client? client,
  }) async {
    final http.Response response;
    try {
      final body = jsonEncode({
        'to': toEmail,
        'replyTo': replyTo,
        'subject': subject,
        'text': textBody,
        'attachments': [
          {
            'filename': attachmentName,
            'content': base64Encode(attachmentBytes),
          }
        ],
      });
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessCode',
      };
      final uri = _apiUri('/api/email');
      response = await (client != null
              ? client.post(uri, headers: headers, body: body)
              : http.post(uri, headers: headers, body: body))
          .timeout(timeout);
    } on TimeoutException {
      return const EmailSendResult(
        error: 'o servidor demorou demais para responder',
        kind: EmailFailureKind.technical,
      );
    } catch (e) {
      debugPrint('Falha de conexão com o serviço de e-mail.');
      return const EmailSendResult(
        error: 'sem conexão com o servidor (confira a internet)',
        kind: EmailFailureKind.technical,
      );
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return const EmailSendResult();
    }

    String message = 'erro ${response.statusCode} no servidor';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['error'] is String) message = decoded['error'];
    } catch (_) {}
    debugPrint('Envio de e-mail recusado pelo servidor (HTTP ${response.statusCode}).');
    return EmailSendResult(error: message, kind: classifyStatus(response.statusCode, message));
  }

  /// Traduz a resposta do /api/email no tipo de falha.
  static EmailFailureKind classifyStatus(int status, String message) {
    if (status == 401 || status == 403 || status == 503) return EmailFailureKind.unauthorized;
    if (status == 400) {
      return message.toLowerCase().contains('destinatário')
          ? EmailFailureKind.invalidAddress
          : EmailFailureKind.rejectedContent;
    }
    if (status == 413) return EmailFailureKind.rejectedContent;
    return EmailFailureKind.technical;
  }
}
