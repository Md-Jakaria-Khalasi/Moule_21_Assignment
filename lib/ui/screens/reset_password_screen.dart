import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:task_manager/data/services/network_caller.dart';
import 'package:task_manager/data/utils/urls.dart';
import 'package:task_manager/ui/screens/sign_in_screen.dart';
import 'package:task_manager/ui/widgets/centered_circular_progress.dart';
import 'package:task_manager/ui/widgets/screen_background.dart';
import '../widgets/snack_bar_message.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  static const String name = '/reset-password';

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _newPasswordTEController =
  TextEditingController();
  final TextEditingController _confirmPasswordTEController =
  TextEditingController();
  late String _email;
  late String _otp;
  bool _resetPasswordInProgress = false;
  bool _isObscureNewPassword = true;
  bool _isObscureConfirmPassword = true;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final data = ModalRoute.of(context)!.settings.arguments as Map;

    _email = data['email'];
    _otp = data['otp'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenBackground(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                const SizedBox(height: 60),
                Text(
                  'Reset Password',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  'Minimum length of password is 8',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  obscureText: _isObscureNewPassword,
                  controller: _newPasswordTEController,
                  validator: (String? value) {
                    if (value?.isEmpty ?? true) {
                      return 'Enter your new password';
                    }
                    if (value!.length < 8) {
                      return 'Enter a password at least 8 digit';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'New Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: _onTapViewNewPasswordButton,
                      icon: Icon(
                        _isObscureNewPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                ),
                // const SizedBox(height: 8),
                TextFormField(
                  obscureText: _isObscureConfirmPassword,
                  controller: _confirmPasswordTEController,
                  validator: (String? value) {
                    if (value?.isEmpty ?? true) {
                      return 'Enter your confirm password';
                    }
                    if (value!.length < 8) {
                      return 'Enter a password at least 8 digit';
                    }
                    if (value != _newPasswordTEController.text) {
                      return 'Password does not match';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'Confirm Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: _onTapViewConfirmPasswordButton,
                      icon: Icon(
                        _isObscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Visibility(
                  visible: _resetPasswordInProgress == false,
                  replacement: CenteredCircularProgress(),
                  child: FilledButton(
                    onPressed: _onTapSubmit,
                    child: Text("Submit"),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                          // text: "Have an account?",
                          children: [
                            TextSpan(
                              style: TextStyle(color: Colors.green),
                              text: ' Sign in',
                              recognizer: TapGestureRecognizer()
                                ..onTap = _onTapSignInButton,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onTapSignInButton() {
    Navigator.pop(context);
  }

  void _onTapSubmit() {
    _resetPassword();
  }

  Future<void> _resetPassword() async {
    _resetPasswordInProgress = true;
    setState(() {});

    Map<String, dynamic> requestBody = {
      "email": _email,
      "OTP": _otp,
      "password": _newPasswordTEController.text,
    };

    final NetworkResponse response = await NetworkCaller.postRequest(
      Urls.resetPasswordUrl,
      body: requestBody,
    );
    _resetPasswordInProgress = false;
    setState(() {});

    if (response.isSuccess) {
      showSnackBarMessage(context, response.body['data']);
      Navigator.pushNamedAndRemoveUntil(
        context,
        SignInScreen.name,
            (predicate) => false,
      );
    } else {
      showSnackBarMessage(context, response.errorMessage);
    }
  }

  void _onTapViewNewPasswordButton() {
    _isObscureNewPassword = !_isObscureNewPassword;
    setState(() {});
  }
  void _onTapViewConfirmPasswordButton() {
    _isObscureConfirmPassword = !_isObscureConfirmPassword;
    setState(() {});
  }
}
