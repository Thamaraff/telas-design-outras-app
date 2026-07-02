import '/flutter_flow/flutter_flow_util.dart';
import 'api_manager.dart';

export 'api_manager.dart' show ApiCallResponse;

const _kStripeSecretKeyFromEnv =
    String.fromEnvironment('STRIPE_SECRET_KEY', defaultValue: '');

class AssinaturaCall {
  static Future<ApiCallResponse> call({
    String? name = 'Assinatura Mensal',
    String? description = 'Asssine por mes',
    String? recorrencia = 'month',
    String? preco = '999',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'Assinatura',
      apiUrl: 'https://api.stripe.com/v1/products',
      callType: ApiCallType.POST,
      headers: {
        if (_kStripeSecretKeyFromEnv.trim().isNotEmpty)
          'Authorization': 'Bearer $_kStripeSecretKeyFromEnv',
      },
      params: {
        'name': name,
        'description': description,
        'default_price_data[currency]': "AUD",
        'default_price_data[recurring[interval]]': recorrencia,
        'default_price_data[unit_amount]': preco,
      },
      bodyType: BodyType.X_WWW_FORM_URL_ENCODED,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class CheckoutCall {
  static Future<ApiCallResponse> call({
    String? customerEmail = 'meu_br_23@gmail.com',
    String? successUrl = 'https://meubr.carrd.co/',
    String? mode = 'subscription',
    String? price = 'price_1PGW95A02obtZvh0r3mOAMlY',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'Checkout',
      apiUrl: 'https://api.stripe.com/v1/checkout/sessions',
      callType: ApiCallType.POST,
      headers: {
        if (_kStripeSecretKeyFromEnv.trim().isNotEmpty)
          'Authorization': 'Bearer $_kStripeSecretKeyFromEnv',
      },
      params: {
        'success_url': successUrl,
        'line_items[0][price]': price,
        'line_items[0][quantity]': 1,
        'mode': mode,
        'customer_email': customerEmail,
      },
      bodyType: BodyType.X_WWW_FORM_URL_ENCODED,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static String? id(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.id''',
      ));
  static String? status(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.payment_status''',
      ));
  static String? url(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.url''',
      ));
}

class VerificarAssinaturaCall {
  static Future<ApiCallResponse> call({
    String? id = 'sub_1NqdStAMnX7Gicj0blpkpwKV',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'Verificar Assinatura',
      apiUrl: 'https://api.stripe.com/v1/subscriptions/${id}',
      callType: ApiCallType.GET,
      headers: {
        if (_kStripeSecretKeyFromEnv.trim().isNotEmpty)
          'Authorization': 'Bearer $_kStripeSecretKeyFromEnv',
      },
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class CancelarAssinaturaCall {
  static Future<ApiCallResponse> call({
    String? id = 'sub_1Nu0hVAMnX7Gicj0v0uRNY7r',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'Cancelar Assinatura',
      apiUrl: 'https://api.stripe.com/v1/subscriptions/${id}',
      callType: ApiCallType.DELETE,
      headers: {
        if (_kStripeSecretKeyFromEnv.trim().isNotEmpty)
          'Authorization': 'Bearer $_kStripeSecretKeyFromEnv',
      },
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class ApiPagingParams {
  int nextPageNumber = 0;
  int numItems = 0;
  dynamic lastResponse;

  ApiPagingParams({
    required this.nextPageNumber,
    required this.numItems,
    required this.lastResponse,
  });

  @override
  String toString() =>
      'PagingParams(nextPageNumber: $nextPageNumber, numItems: $numItems, lastResponse: $lastResponse,)';
}
