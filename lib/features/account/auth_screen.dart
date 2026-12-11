import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/session.dart';
import '../../data/photo_picker.dart';
import '../../widgets/common.dart';
import '../../widgets/ghat_header.dart';
import '../location/service.dart';
import 'account_api.dart';
import 'camera_stub.dart' if (dart.library.js_interop) 'camera_web.dart';

enum _Step {
  login,
  register,
  loginPhoto,
  forgot,
  resetCode,
  resetPassword,
  enroll,
  totp,
}

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.staff = false});

  final bool staff;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _emailField = GlobalKey<FormFieldState<String>>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _code = TextEditingController();
  _Step _step = _Step.login;
  String? _grant, _setupKey, _message, _error;
  String? _sentRegistrationEmail;
  Uint8List? _photo;
  bool _busy = false;
  bool _showPassword = false;

  String get _address => _email.text.trim().toLowerCase();

  @override
  void dispose() {
    _forgetPhoto();
    for (final controller in [_email, _password, _name, _code]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _forgetPhoto() {
    final previous = _photo;
    _photo = null;
    if (previous != null) unawaited(MemoryImage(previous).evict());
  }

  void _move(_Step step, {String? message}) {
    if (!mounted) return;
    _password.clear();
    _code.clear();
    if (_step == _Step.register) _name.clear();
    setState(() {
      if (step == _Step.login) {
        _grant = null;
        _setupKey = null;
        _sentRegistrationEmail = null;
      }
      _step = step;
      _error = null;
      _message = message;
      _showPassword = false;
      _forgetPhoto();
    });
  }

  void _back() {
    if (_busy) return;
    switch (_step) {
      case _Step.login:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/entry');
        }
      case _Step.resetCode || _Step.resetPassword:
        _move(_Step.forgot);
      default:
        _move(_Step.login);
    }
  }

  void _factor(Json data) {
    _grant = data['grant'] as String;
    _setupKey = data['setupKey'] as String?;
    _move(
      data['factor'] == 'email' ? _Step.enroll : _Step.totp,
      message: data['factor'] == 'email' ? context.l.accountCodeSent : null,
    );
  }

  Future<void> _capture() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final image = kIsWeb
          ? await captureWebPhoto(context.l.accountPhoto, context.l.cancel)
          : await ref.read(photoPickerProvider)(ImageSource.camera);
      if (image != null && mounted) {
        setState(() {
          _forgetPhoto();
          _photo = image;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = context.l.accountPhotoError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signedIn(Json response) async {
    if (!mounted) return;
    await ref.read(sessionProvider.notifier).signedIn(response);
  }

  void _showError(Object error) {
    if (!mounted) return;
    final l = context.l;
    final status = error is ServiceError ? error.status : null;
    setState(() {
      _error = switch (status) {
        429 => l.accountThrottle,
        503 || null => l.accountUnavailable,
        _ => l.accountError,
      };
    });
  }

  Future<void> _sendRegistrationCode() async {
    if (_busy || !_emailField.currentState!.validate()) return;
    final address = _address;
    final resend = address == _sentRegistrationEmail;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AccountApi.post(
        resend ? 'yatri/register/resend' : 'yatri/register/start',
        {'email': address},
      );
      if (!mounted) return;
      _code.clear();
      setState(() {
        _sentRegistrationEmail = address;
        _grant = null;
        _message = context.l.accountCodeSent;
      });
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _register(
    String email,
    String code,
    String password,
    Uint8List photo,
  ) async {
    if (_grant == null) {
      final result = await AccountApi.post('yatri/register/verify', {
        'email': email,
        'code': code,
      });
      if (!mounted) return;
      _grant = result['grant'] as String;
    }
    try {
      await AccountApi.post('yatri/register/complete', {
        'grant': _grant,
        'displayName': _name.text.trim(),
        'password': password,
        'photo': base64Encode(photo),
      });
    } on ServiceError catch (error) {
      if (error.status != 401) rethrow;
      if (!mounted) return;
      _code.clear();
      setState(() {
        _grant = null;
        _message = null;
        _error = context.l.accountRequestNewCode;
      });
      return;
    }
    if (mounted) _move(_Step.login, message: context.l.accountDone);
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l = context.l;
    final email = _address;
    final password = _password.text;
    final code = _code.text.trim();
    final photo = _photo;
    if ((_step == _Step.register || _step == _Step.loginPhoto) &&
        photo == null) {
      setState(() => _error = l.accountPhotoRequired);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final contact = {'email': email};
      final verification = {...contact, 'code': code};
      Json grant() => {'grant': _grant};
      switch (_step) {
        case _Step.login:
          final data = await AccountApi.post(
            widget.staff ? 'staff/login' : 'yatri/login/start',
            {...contact, 'password': password, 'client': AccountApi.client},
          );
          if (!mounted) return;
          if (widget.staff) {
            _factor(data);
          } else {
            _grant = data['grant'] as String;
            _move(_Step.loginPhoto);
          }
        case _Step.register:
          await _register(email, code, password, photo!);
        case _Step.loginPhoto:
          await _signedIn(
            await AccountApi.post('yatri/login/complete', {
              ...grant(),
              'photo': base64Encode(photo!),
            }),
          );
        case _Step.forgot:
          await AccountApi.post('password/forgot', contact);
          _move(_Step.resetCode, message: l.accountCodeSent);
        case _Step.resetCode:
          final data = await AccountApi.post('password/verify', verification);
          _grant = data['grant'] as String;
          _move(_Step.resetPassword);
        case _Step.resetPassword:
          await AccountApi.post('password/reset', {
            ...grant(),
            'password': password,
          });
          _move(_Step.login, message: l.accountDone);
        case _Step.enroll:
          final data = await AccountApi.post('mfa/enroll', {
            ...grant(),
            'code': code,
          });
          if (mounted) _factor(data);
        case _Step.totp:
          await _signedIn(
            await AccountApi.post('mfa/verify', {
              ...grant(),
              'code': code,
              'kind': 'totp',
            }),
          );
      }
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final registering = _step == _Step.register;
    final codeSent = registering && _address == _sentRegistrationEmail;
    final email = {
      _Step.login,
      _Step.register,
      _Step.forgot,
      _Step.resetCode,
    }.contains(_step);
    final code = {
      _Step.register,
      _Step.resetCode,
      _Step.enroll,
      _Step.totp,
    }.contains(_step);
    final photo = registering || _step == _Step.loginPhoto;
    final newPassword = registering || _step == _Step.resetPassword;
    final heading = widget.staff ? l.accountStaffLogin : l.accountYatriLogin;
    return PopScope(
      canPop: _step == _Step.login && !_busy && context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(registering ? l.accountRegister : heading),
          leading: BackButton(onPressed: _back),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (!registering) const GhatHeader(),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _form,
                    child: Gapped(
                      gap: 14,
                      children: [
                        if (registering)
                          TextFormField(
                            controller: _name,
                            readOnly: _busy,
                            autofillHints: const [AutofillHints.name],
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: l.accountName,
                            ),
                            validator: (value) =>
                                (value ?? '').trim().length >= 2
                                ? null
                                : l.errRequired,
                          ),
                        if (email)
                          TextFormField(
                            key: _emailField,
                            controller: _email,
                            readOnly: _busy,
                            decoration: InputDecoration(
                              labelText: l.accountEmail,
                            ),
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            onChanged: registering
                                ? (_) => setState(() => _error = null)
                                : null,
                            validator: (value) => (value ?? '').contains('@')
                                ? null
                                : l.accountEmail,
                          ),
                        if (registering)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: OutlinedButton(
                              onPressed: _busy ? null : _sendRegistrationCode,
                              child: Text(
                                codeSent ? l.accountResendCode : l.accountSend,
                              ),
                            ),
                          ),
                        if (code)
                          TextFormField(
                            controller: _code,
                            readOnly: _busy,
                            decoration: InputDecoration(
                              labelText: l.accountCode,
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            autofillHints: const [AutofillHints.oneTimeCode],
                            validator: (value) {
                              if (registering && !codeSent) {
                                return l.accountSendCodeFirst;
                              }
                              return RegExp(r'^\d{6}$').hasMatch(value ?? '')
                                  ? null
                                  : l.accountCode;
                            },
                          ),
                        if (_step == _Step.login || newPassword)
                          TextFormField(
                            controller: _password,
                            readOnly: _busy,
                            obscureText: !_showPassword,
                            decoration: InputDecoration(
                              labelText: _step == _Step.resetPassword
                                  ? l.accountNewPassword
                                  : l.accountPassword,
                              helperText: newPassword
                                  ? l.accountPasswordLength
                                  : null,
                              suffixIcon: IconButton(
                                tooltip: _showPassword
                                    ? l.accountHidePassword
                                    : l.accountShowPassword,
                                icon: Icon(
                                  _showPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: _busy
                                    ? null
                                    : () => setState(
                                        () => _showPassword = !_showPassword,
                                      ),
                              ),
                            ),
                            autofillHints: [
                              newPassword
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            validator: (value) =>
                                (value?.length ?? 0) >= (newPassword ? 15 : 1)
                                ? null
                                : newPassword
                                ? l.accountPasswordLength
                                : l.errRequired,
                          ),
                        if (_step == _Step.totp && _setupKey != null) ...[
                          Text(l.accountSetup),
                          SelectableText(_setupKey!),
                        ],
                        if (photo) ...[
                          if (registering) Text(l.accountProfilePhotoNotice),
                          if (_photo != null)
                            Image.memory(
                              _photo!,
                              height: 170,
                              fit: BoxFit.contain,
                            ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _capture,
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: Text(
                              _photo == null ? l.accountPhoto : l.accountRetake,
                            ),
                          ),
                        ],
                        if (_message != null && (!registering || codeSent))
                          Text(_message!),
                        if (_error != null)
                          Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        if (_busy) const LinearProgressIndicator(),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: Text(
                            registering
                                ? l.accountRegister
                                : code
                                ? l.accountVerify
                                : _step == _Step.forgot
                                ? l.accountSend
                                : l.accountSubmit,
                          ),
                        ),
                        if (_step == _Step.login) ...[
                          TextButton(
                            onPressed: _busy ? null : () => _move(_Step.forgot),
                            child: Text(l.accountForgot),
                          ),
                          if (!widget.staff)
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => _move(_Step.register),
                              child: Text(l.accountRegister),
                            ),
                        ] else if (_step == _Step.resetCode)
                          TextButton(
                            onPressed: _busy ? null : _back,
                            child: Text(l.accountSend),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
