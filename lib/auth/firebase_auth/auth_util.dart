import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '/backend/backend.dart';
import 'package:stream_transform/stream_transform.dart';
import 'firebase_auth_manager.dart';

export 'firebase_auth_manager.dart';

final _authManager = FirebaseAuthManager();
FirebaseAuthManager get authManager => _authManager;

String get currentUserEmail =>
    currentUserDocument?.email ?? currentUser?.email ?? '';

const String kPrimaryAdminEmail = 'meu.br.au.23@gmail.com';

bool get currentUserIsAdmin {
  final email = currentUserEmail.trim().toLowerCase();
  final byEmail = email == kPrimaryAdminEmail;
  final byFlag =
      (currentUserDocument?.snapshotData['isAdmin'] as bool?) ?? false;
  return byEmail || byFlag;
}

String get currentUserUid => currentUser?.uid ?? '';

String get currentUserDisplayName =>
    currentUserDocument?.displayName ?? currentUser?.displayName ?? '';

String get currentUserPhoto =>
    currentUserDocument?.photoUrl ?? currentUser?.photoUrl ?? '';

String get currentPhoneNumber =>
    currentUserDocument?.phoneNumber ?? currentUser?.phoneNumber ?? '';

String get currentJwtToken => _currentJwtToken ?? '';

bool get currentUserEmailVerified =>
    FirebaseAuth.instance.currentUser?.emailVerified ??
    currentUser?.emailVerified ??
    false;

bool _isTrustedSocialProvider(User? user) {
  if (user == null) return false;
  final providerIds = user.providerData.map((p) => p.providerId).toSet();
  return providerIds.contains('google.com') ||
      providerIds.contains('apple.com');
}

Future<bool> _refreshAndCheckEmailVerified() async {
  try {
    await FirebaseAuth.instance.currentUser?.reload();
  } catch (_) {}
  await authManager.refreshUser();
  final refreshedUser = FirebaseAuth.instance.currentUser;
  if (_isTrustedSocialProvider(refreshedUser)) {
    return true;
  }
  return FirebaseAuth.instance.currentUser?.emailVerified ??
      currentUser?.emailVerified ??
      false;
}

Future<bool> ensureEmailVerifiedOrShowDialog(
  BuildContext context, {
  String? customMessage,
}) async {
  final isVerified = await _refreshAndCheckEmailVerified();
  if (isVerified) return true;

  await showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Verifique seu email'),
      content: Text(
        customMessage ??
            'Verifique seu e-mail.\nEnviamos um link de confirmação.\nCaso não apareça, verifique na caixa de Spam.',
      ),
      actions: [
        TextButton(
          onPressed: () async {
            Navigator.of(dialogContext).pop();
            await authManager.sendEmailVerification();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Email de verificação reenviado.'),
              ),
            );
          },
          child: const Text('Reenviar email'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Ok'),
        ),
      ],
    ),
  );

  return false;
}

Future<void> showEmailVerificationPromptDialog(BuildContext context) async {
  await showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Verifique seu email'),
      content: const Text(
        'Verifique seu e-mail.\nEnviamos um link de confirmação.\nCaso não apareça, verifique na caixa de Spam.',
      ),
      actions: [
        TextButton(
          onPressed: () async {
            Navigator.of(dialogContext).pop();
            await authManager.sendEmailVerification();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Email de verificação reenviado.'),
              ),
            );
          },
          child: const Text('Reenviar email'),
        ),
        TextButton(
          onPressed: () async {
            final isVerified = await _refreshAndCheckEmailVerified();
            if (isVerified) {
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Email verificado com sucesso.'),
                ),
              );
              return;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ainda não encontramos a verificação.'),
              ),
            );
          },
          child: const Text('Já verifiquei'),
        ),
      ],
    ),
  );
}

/// Create a Stream that listens to the current user's JWT Token, since Firebase
/// generates a new token every hour.
String? _currentJwtToken;
final jwtTokenStream = FirebaseAuth.instance
    .idTokenChanges()
    .map((user) async => _currentJwtToken = await user?.getIdToken())
    .asBroadcastStream();

DocumentReference? get currentUserReference =>
    loggedIn ? UsersRecord.collection.doc(currentUser!.uid) : null;

UsersRecord? currentUserDocument;
final authenticatedUserStream = FirebaseAuth.instance
    .authStateChanges()
    .map<String>((user) => user?.uid ?? '')
    .switchMap(
      (uid) => uid.isEmpty
          ? Stream.value(null)
          : UsersRecord.getDocument(UsersRecord.collection.doc(uid))
              .handleError((_) {}),
    )
    .map((user) {
  currentUserDocument = user;

  return currentUserDocument;
}).asBroadcastStream();

class AuthUserStreamWidget extends StatelessWidget {
  const AuthUserStreamWidget({Key? key, required this.builder})
      : super(key: key);

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: authenticatedUserStream,
        builder: (context, _) => builder(context),
      );
}
