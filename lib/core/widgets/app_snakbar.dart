import 'package:flutter/material.dart';

import 'package:roadik/core/utils/app_toast.dart';

class AppSnackbar {
  static void showError(BuildContext context, {required String messageKey}) {
    AppToast.showError(context, messageKey);
  }

  static void showSuccess(BuildContext context, {required String messageKey}) {
    AppToast.showSuccess(context, messageKey);
  }
}
