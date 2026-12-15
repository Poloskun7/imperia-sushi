import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../core/ui/night_bar_page.dart';
import '../core/ui/night_bar_panel.dart';
import 'legal_document.dart';
import 'session_cubit.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({required this.backTo, super.key});

  final String backTo;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _phone = TextEditingController();
  final _name = TextEditingController();
  bool _register = false;
  bool _privacy = false;
  bool _consent = false;
  bool _invalidPhone = false;

  @override
  void dispose() {
    _phone.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final accepted = context.read<SessionCubit>().start(
      phone: _phone.text,
      name: _register ? _name.text : '',
      acceptedPolicy: _privacy,
      acceptedConsent: _consent,
    );
    if (!accepted) setState(() => _invalidPhone = true);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return NightBarPage(
      maxWidth: 480,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => context.goNamed(widget.backTo),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(strings.back),
          ),
        ),
        Text(
          _register ? strings.register : strings.signIn,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text(strings.signIn),
              selected: !_register,
              onSelected: (_) => setState(() => _register = false),
            ),
            ChoiceChip(
              label: Text(strings.register),
              selected: _register,
              onSelected: (_) => setState(() => _register = true),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('account-phone'),
          controller: _phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          decoration: InputDecoration(
            labelText: strings.phone,
            hintText: '+374',
            errorText: _invalidPhone ? strings.invalidPhone : null,
          ),
          onChanged: (_) {
            if (_invalidPhone) setState(() => _invalidPhone = false);
          },
        ),
        if (_register) ...[
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('account-name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            decoration: InputDecoration(labelText: strings.optionalName),
          ),
        ],
        const SizedBox(height: 16),
        NightBarPanel(
          child: Column(
            children: [
              _DocumentCheck(
                document: LegalDocument.privacy,
                value: _privacy,
                onChanged: (value) => setState(() => _privacy = value ?? false),
              ),
              const Divider(height: 1),
              _DocumentCheck(
                document: LegalDocument.consent,
                value: _consent,
                onChanged: (value) => setState(() => _consent = value ?? false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('submit-auth'),
          onPressed: _privacy && _consent ? _submit : null,
          child: Text(_register ? strings.createAccount : strings.signIn),
        ),
      ],
    );
  }
}

class _DocumentCheck extends StatelessWidget {
  const _DocumentCheck({
    required this.document,
    required this.value,
    required this.onChanged,
  });

  final LegalDocument document;
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final title = document.title(strings);
    return Row(
      children: [
        Semantics(
          label: title,
          child: Checkbox(
            key: ValueKey(document),
            value: value,
            onChanged: onChanged,
          ),
        ),
        Expanded(
          child: TextButton(
            style: TextButton.styleFrom(
              alignment: AlignmentDirectional.centerStart,
            ),
            onPressed: () => document.open(context),
            child: Text(title),
          ),
        ),
      ],
    );
  }
}
