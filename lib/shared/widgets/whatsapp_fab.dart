import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/network/dio_client.dart';
import '../../design_system/lexi_tokens.dart';
import '../../l10n/l10n.dart';

/// The approved store number, used whenever the store setting is empty or
/// is not a usable international number.
const String kApprovedWhatsappNumber = '963980875162';

/// Returns digits in international form (no `+`, no leading zeros), or null
/// when [raw] cannot safely be used as a wa.me target. Local numbers that
/// start with a single 0 are rejected on purpose: without a country code the
/// chat would open with the wrong person.
String? normalizeWhatsappNumber(String? raw) {
  var value = (raw ?? '').trim();
  if (value.isEmpty) return null;
  if (!RegExp(r'^[+0-9\s().-]+$').hasMatch(value)) return null;
  value = value.replaceAll(RegExp(r'[\s().-]'), '');
  if (value.startsWith('+')) {
    value = value.substring(1);
  } else if (value.startsWith('00')) {
    value = value.substring(2);
  } else if (value.startsWith('0')) {
    return null;
  }
  if (!RegExp(r'^[1-9][0-9]{7,14}$').hasMatch(value)) return null;
  return value;
}

/// The number to chat with: the store setting when valid, else the approved one.
final whatsappNumberProvider = FutureProvider<String>((ref) async {
  try {
    final response = await ref
        .read(dioClientProvider)
        .get('/lexi/v1/app/config');
    final data = response.data;
    final root = data is Map && data['data'] is Map ? data['data'] : data;
    final support = root is Map ? root['support'] : null;
    final number = support is Map
        ? normalizeWhatsappNumber(support['whatsapp']?.toString())
        : null;
    return number ?? kApprovedWhatsappNumber;
  } catch (_) {
    return kApprovedWhatsappNumber;
  }
});

/// Floating button that opens a WhatsApp chat with the store.
class WhatsAppFab extends ConsumerWidget {
  const WhatsAppFab({super.key});

  static Uri chatUriFor(String number) => Uri.parse('https://wa.me/$number');

  Future<void> _open(BuildContext context, String number) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = context.l10n.couldNotOpenWhatsappOnThis;
    var opened = false;
    try {
      opened = await launchUrl(
        chatUriFor(number),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // While the setting loads (or if it fails) the approved number is used,
    // so the button always works.
    final number =
        ref.watch(whatsappNumberProvider).valueOrNull ??
        kApprovedWhatsappNumber;
    return FloatingActionButton(
      heroTag: 'lexi-whatsapp',
      tooltip: context.l10n.contactOnWhatsapp,
      backgroundColor: const Color(0xFF25D366),
      foregroundColor: LexiColors.brandWhite,
      shape: const CircleBorder(),
      onPressed: () => unawaited(_open(context, number)),
      child: const FaIcon(FontAwesomeIcons.whatsapp, size: 30),
    );
  }
}
