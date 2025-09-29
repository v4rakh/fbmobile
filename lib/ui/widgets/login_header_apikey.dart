import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';

import '../shared/app_colors.dart';
import 'login_text_field.dart';

class LoginApiKeyHeaders extends StatelessWidget {
  final TextEditingController uriController;
  final TextEditingController apiKeyController;

  final String? validationMessage;

  const LoginApiKeyHeaders({
    super.key,
    required this.uriController,
    required this.apiKeyController,
    this.validationMessage,
  });

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Column(
        children: <Widget>[
          validationMessage != null
              ? Text(
                  validationMessage!,
                  style: const TextStyle(color: redColor),
                )
              : Container(),
          LoginTextField(
            uriController,
            translate('login.url_placeholder'),
            const Icon(Icons.link),
            keyboardType: TextInputType.url,
            autofillHints: [AutofillHints.url],
          ),
          LoginTextField(
            apiKeyController,
            translate('login.apikey_placeholder'),
            const Icon(Icons.vpn_key),
            obscureText: true,
            autofillHints: [AutofillHints.password],
          ),
        ],
      ),
    );
  }
}
