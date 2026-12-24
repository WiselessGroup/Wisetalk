// Instead of the app while the system's key store doesn't answer: nothing
// can be read, and starting over would write over what is there.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/connection.dart';
import '../data/servers.dart';
import '../data/session.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';

class SecretsUnavailableScreen extends ConsumerWidget {
  const SecretsUnavailableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    return CenteredCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Masthead(),
          const SizedBox(height: 20),
          ErrorBox(texts.secretsUnavailable),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              ref.invalidate(serversProvider);
              ref.invalidate(sessionProvider);
              ref.invalidate(connectionProvider);
            },
            child: Text(texts.tryAgain),
          ),
        ],
      ),
    );
  }
}
