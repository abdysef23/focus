import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';

Future<bool> showAuthDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => const _AuthDialog(),
  );
  return result ?? false;
}

class _AuthDialog extends ConsumerStatefulWidget {
  const _AuthDialog();

  @override
  ConsumerState<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends ConsumerState<_AuthDialog> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.length < 6) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      final auth = ref.read(authControllerProvider.notifier);
      if (_isSignUp) {
        final signedIn = await auth.signUpWithEmail(
          email: email,
          password: password,
        );
        if (!mounted) return;
        if (signedIn) {
          await ref.read(syncControllerProvider.notifier).syncNow();
          if (mounted) Navigator.of(context).pop(true);
        } else {
          setState(() {
            _isSubmitting = false;
            _errorText = l10n.authCheckEmailConfirmation;
          });
        }
      } else {
        await auth.signInWithEmail(email: email, password: password);
        if (!mounted) return;
        await ref.read(syncControllerProvider.notifier).syncNow();
        if (mounted) Navigator.of(context).pop(true);
      }
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = err.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(_isSignUp ? l10n.authSignUpTitle : l10n.authSignInTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l10n.authEmailLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(labelText: l10n.authPasswordLabel),
                onSubmitted: (_) => _isSubmitting ? null : _submit(),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isSubmitting
                    ? null
                    : () => setState(() {
                          _isSignUp = !_isSignUp;
                          _errorText = null;
                        }),
                child: Text(
                  _isSignUp ? l10n.authSwitchToSignIn : l10n.authSwitchToSignUp,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  _isSignUp ? l10n.authSignUpButton : l10n.authSignInButton,
                ),
        ),
      ],
    );
  }
}
