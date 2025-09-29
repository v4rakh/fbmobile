import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';

import '../shared/app_colors.dart';
import 'login_text_field.dart';

class LoginCredentialsHeaders extends StatelessWidget {
  final TextEditingController uriController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;

  final String? validationMessage;

  const LoginCredentialsHeaders({
    super.key,
    required this.uriController,
    required this.usernameController,
    required this.passwordController,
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
            usernameController,
            translate('login.username_placeholder'),
            const Icon(Icons.person),
            keyboardType: TextInputType.name,
            autofillHints: [AutofillHints.username],
          ),
          LoginTextField(
            passwordController,
            translate('login.password_placeholder'),
            const Icon(Icons.vpn_key),
            autofillHints: [AutofillHints.password],
            obscureText: true,
          ),
        ],
      ),
    );
  }
}
