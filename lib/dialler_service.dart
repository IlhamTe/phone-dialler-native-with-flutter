import 'package:flutter/services.dart';

class DiallerService {
  DiallerService._();

  static const MethodChannel _channel = MethodChannel(
    'com.example.app/dialler',
  );

  /// Launches the native phone dialler with [phoneNumber].
  /// Returns true on success, throws [PlatformException] on failure.
  static Future<bool> makeCall(String phoneNumber) async {
    try {
      final bool result = await _channel.invokeMethod('makeCall', {
        'phoneNumber': phoneNumber,
      });
      return result;
    } on PlatformException catch (e) {
      // e.code  => 'INVALID_ARGUMENT' | 'INVALID_NUMBER' |
      //            'NOT_SUPPORTED'    | 'CALL_FAILED'    | 'URL_ERROR'
      throw PlatformException(
        code: e.code,
        message: e.message,
        details: e.details,
      );
    }
  }
}
