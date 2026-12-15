import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/generated/app_localizations.dart';
import '../account/auth_screen.dart';
import '../account/legal_document.dart';
import '../account/session_cubit.dart';
import '../core/ui/night_bar_page.dart';
import '../core/ui/night_bar_panel.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return NightBarPage(
      maxWidth: 620,
      children: [
        Text(strings.more, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        NightBarPanel(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(strings.account),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.goNamed('account'),
              ),
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(strings.contacts),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.goNamed('contacts'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(strings.documents, style: Theme.of(context).textTheme.titleLarge),
        for (final document in LegalDocument.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(document.title(strings)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => document.open(context),
          ),
      ],
    );
  }
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    if (session == null) return const AuthScreen(backTo: 'more');

    final strings = AppLocalizations.of(context)!;
    return NightBarPage(
      maxWidth: 620,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => context.goNamed('more'),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(strings.back),
          ),
        ),
        Text(
          strings.account,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        NightBarPanel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(session.name ?? strings.phone),
            subtitle: Text(session.phone),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: context.read<SessionCubit>().signOut,
          child: Text(strings.signOut),
        ),
      ],
    );
  }
}

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  static const _phone = '+37494831828';
  static final _map = Uri.https(
    'yandex.com',
    '/maps/org/imperia_sushi/214244312152/',
  );
  static final _attribution = Uri.https('www.openstreetmap.org', '/copyright');
  static const _location = LatLng(40.14266, 44.51760);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return NightBarPage(
      maxWidth: 620,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => context.goNamed('more'),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(strings.back),
          ),
        ),
        Text(
          strings.contacts,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: SizedBox(
            height: 230,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _location,
                initialZoom: 16,
                minZoom: 13,
                maxZoom: 19,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                interactionOptions: const InteractionOptions(
                  flags:
                      InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'imperia-sushi',
                  panBuffer: 0,
                ),
                const MarkerLayer(
                  markers: [
                    Marker(
                      point: _location,
                      width: 42,
                      height: 42,
                      alignment: Alignment.topCenter,
                      child: Icon(
                        Icons.location_on,
                        size: 42,
                        color: Color(0xFFAF381D),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: TextButton(
                      onPressed: () => _open(context, _attribution),
                      child: const Text('© OpenStreetMap'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        NightBarPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined),
              const SizedBox(height: 8),
              Text(strings.pickupAddress),
              const Text('11:00–23:00'),
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () =>
                    _open(context, Uri(scheme: 'tel', path: _phone)),
                icon: const Icon(Icons.phone_outlined),
                label: const Text('+374 94 83 18 28'),
              ),
              FilledButton.icon(
                onPressed: () => _open(context, _map),
                icon: const Icon(Icons.map_outlined),
                label: Text(strings.openMap),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // The operating system could not open a handler.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.actionUnavailable)),
    );
  }
}
