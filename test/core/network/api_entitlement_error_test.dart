import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';

void main() {
  test('envelope failure keeps entitlement metadata and server message', () {
    final response = Response<dynamic>(
      requestOptions: RequestOptions(path: '/reels/1/publish'),
      statusCode: 422,
      data: {
        'status': false,
        'message': 'Listing limit reached',
        'errors': {'plan': ['Limit reached']},
        'meta': {'entitlement_code': 'listing_limit', 'upgrade_hint': true},
      },
    );

    expect(
      () => ApiResponseParser.requireData<dynamic>(
        response,
        parser: (data) => data,
      ),
      throwsA(
        isA<ApiException>()
            .having((error) => error.message, 'message', 'Listing limit reached')
            .having((error) => error.entitlementCode, 'code', 'listing_limit')
            .having((error) => error.upgradeHint, 'upgrade', true),
      ),
    );
  });

  test('Dio failure keeps entitlement metadata and absent metadata is safe', () {
    final request = RequestOptions(path: '/billing/checkout/plans/pro');
    final exception = ApiResponseParser.exceptionFromDio(
      DioException(
        requestOptions: request,
        response: Response<dynamic>(
          requestOptions: request,
          statusCode: 422,
          data: {
            'message': 'Billing disabled',
            'meta': {'entitlement_code': 'billing_disabled', 'upgrade_hint': false},
          },
        ),
      ),
    );

    expect(exception.entitlementCode, 'billing_disabled');
    expect(exception.upgradeHint, isFalse);
    expect(const ApiException(message: 'Other').entitlementCode, isNull);
    expect(const ApiException(message: 'Other').upgradeHint, isFalse);
  });
}
