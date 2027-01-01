import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/cloud/cloud_auth.dart';
import '../../../core/cloud/cloud_providers.dart';
import '../../../core/cloud/cloud_sync.dart';
import '../../../core/data/data_providers.dart';
import '../../../core/sync/outbox_processor.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../isnad/presentation/isnad_providers.dart';
import '../../review/presentation/review_providers.dart';
import '../../../core/router/app_routes.dart';

import 'package:go_router/go_router.dart';

/// الحساب والمزامنة. بلا مشروع Supabase مُعد عند البناء يبقى التطبيق محليًا
/// بالكامل، وتشرح الشاشة ذلك فقط.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authGatewayProvider).value;
    // يتغير بالدخول والخروج فيعيد بناء الشاشة.
    ref.watch(currentOwnerIdProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AtharSpacing.lg),
        children: [
          if (auth == null)
            const Center(child: CircularProgressIndicator())
          else if (auth is! CloudAuth)
            _Note(l10n.accountLocalOnly, key: const Key('account-local-only'))
          else if (auth.currentUser.isGuest)
            _SignInForm(auth)
          else
            _SignedIn(auth),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AtharSpacing.lg),
      child: Text(text),
    ),
  );
}

class _SignInForm extends ConsumerStatefulWidget {
  const _SignInForm(this.auth);
  final CloudAuth auth;

  @override
  ConsumerState<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends ConsumerState<_SignInForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _go({required bool create}) async {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (!email.contains('@') || _password.text.length < 8) {
      setState(() => _message = l10n.accountInvalidInput);
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final outcome = create
          ? await widget.auth.signUp(email, _password.text)
          : await widget.auth.signIn(email, _password.text);
      if (!mounted) return;
      _password.clear();
      setState(() {
        _message = outcome == SignInOutcome.confirmEmail
            ? l10n.accountConfirmEmail
            : null;
      });
    } on SyncOffline {
      if (mounted) setState(() => _message = l10n.accountOffline);
    } on SyncRejected {
      if (mounted) setState(() => _message = l10n.accountRejected);
    } on Object {
      if (mounted) setState(() => _message = l10n.accountFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Note(l10n.accountGuestNote),
        const SizedBox(height: AtharSpacing.lg),
        TextField(
          key: const Key('account-email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.accountEmail),
        ),
        const SizedBox(height: AtharSpacing.md),
        TextField(
          key: const Key('account-password'),
          controller: _password,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.accountPassword),
        ),
        const SizedBox(height: AtharSpacing.lg),
        FilledButton(
          key: const Key('account-sign-in'),
          onPressed: _busy ? null : () => _go(create: false),
          child: Text(l10n.accountSignIn),
        ),
        const SizedBox(height: AtharSpacing.sm),
        OutlinedButton(
          key: const Key('account-sign-up'),
          onPressed: _busy ? null : () => _go(create: true),
          child: Text(l10n.accountSignUp),
        ),
        if (_message != null) ...[
          const SizedBox(height: AtharSpacing.md),
          Text(_message!, key: const Key('account-message')),
        ],
      ],
    );
  }
}

class _SignedIn extends ConsumerWidget {
  const _SignedIn(this.auth);
  final CloudAuth auth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final report = ref.watch(syncStatusProvider);
    final reviewer =
        (ref.watch(reviewRolesProvider).value ?? const {}).isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Icons.account_circle_outlined),
          title: Text(auth.email ?? ''),
          subtitle: Text(l10n.accountSignedIn),
        ),
        ListTile(
          key: const Key('account-sync-state'),
          leading: const Icon(Icons.sync_rounded),
          title: Text(_state(l10n, report)),
          subtitle: report == null
              ? null
              : Text(
                  l10n.accountSyncCounts(
                    report.pushed,
                    report.pulled,
                    report.pending,
                  ),
                ),
        ),
        FilledButton.icon(
          key: const Key('account-sync-now'),
          icon: const Icon(Icons.sync_rounded),
          label: Text(l10n.accountSyncNow),
          onPressed: () async {
            await ref.read(syncStatusProvider.notifier).run();
            ref.read(isnadRefreshProvider.notifier).bump();
          },
        ),
        if (reviewer)
          ListTile(
            key: const Key('account-review'),
            leading: const Icon(Icons.fact_check_outlined),
            title: Text(l10n.reviewEntry),
            subtitle: Text(l10n.reviewEntrySubtitle),
            onTap: () => context.push(AppRoutes.review),
          ),
        const SizedBox(height: AtharSpacing.sm),
        OutlinedButton(
          key: const Key('account-sign-out'),
          onPressed: auth.signOut,
          child: Text(l10n.accountSignOut),
        ),
        const SizedBox(height: AtharSpacing.md),
        Text(
          l10n.accountSignOutNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  static String _state(AppLocalizations l10n, SyncReport? r) =>
      switch (r?.state) {
        null || SyncState.idle => l10n.accountSyncIdle,
        SyncState.done => l10n.accountSyncDone,
        SyncState.offline => l10n.accountSyncOffline,
        SyncState.signedOut => l10n.accountSyncIdle,
        SyncState.failed => l10n.accountSyncFailed,
      };
}
