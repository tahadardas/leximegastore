import 'dart:async';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../design_system/lexi_tokens.dart';
import '../../l10n/l10n.dart';

/// Floating button that opens a WhatsApp chat with the store.
class WhatsAppFab extends StatelessWidget {
  const WhatsAppFab({super.key});

  static final Uri chatUri = Uri.parse('https://wa.me/963980875162');

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = context.l10n.couldNotOpenWhatsappOnThis;
    var opened = false;
    try {
      opened = await launchUrl(chatUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'lexi-whatsapp',
      tooltip: context.l10n.contactOnWhatsapp,
      backgroundColor: const Color(0xFF25D366),
      foregroundColor: LexiColors.brandWhite,
      shape: const CircleBorder(),
      onPressed: () => unawaited(_open(context)),
      child: const FaIcon(FontAwesomeIcons.whatsapp, size: 30),
    );
  }
}
