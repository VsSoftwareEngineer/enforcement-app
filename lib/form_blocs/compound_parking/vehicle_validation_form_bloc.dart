import 'dart:async';

import 'package:eo_apk_mbk_v2/helpers/shared_preferences.dart';
import 'package:eo_apk_mbk_v2/helpers/validators.dart';
import 'package:flutter_form_bloc/flutter_form_bloc.dart';

class VehicleValidationFormBloc extends FormBloc<String, String> {
  final plateNumber = TextFieldBloc(validators: [InputValidator.required]);

  VehicleValidationFormBloc() {
    addFieldBlocs(fieldBlocs: [plateNumber]);
  }

  @override
  FutureOr<void> onSubmitting() async {
    try {
      String token = await SharedPreferencesHelper.getTokenTM();

      // If token is empty, reload and save it
      if (token.isEmpty) {
        await SharedPreferencesHelper.saveTokenTM(token);
      }

      // Button been pushed
      await SharedPreferencesHelper.btnCheckPush(push: true);
    } catch (e) {
      emitFailure(failureResponse: 'Check Your Internet Connection.');
    }
  }
}
