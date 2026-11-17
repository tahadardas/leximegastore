import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../design_system/lexi_tokens.dart';
import '../../l10n/l10n.dart';

class OfflineBanner extends StatefulWidget {
  final VoidCallback? onRetry;

  const OfflineBanner({super.key, this.onRetry});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<dynamic>? _subscription;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _checkNow();
    _subscription = _connectivity.onConnectivityChanged.listen((event) {
      _updateOffline(event);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _checkNow() async {
    final result = await _connectivity.checkConnectivity();
    if (!mounted) {
      return;
    }
    _updateOffline(result);
  }

  void _updateOffline(dynamic result) {
    final offline = _isOffline(result);
    if (offline == _offline) {
      return;
    }
    setState(() => _offline = offline);
  }

  bool _isOffline(dynamic result) {
    if (result is ConnectivityResult) {
      return result == ConnectivityResult.none;
    }

    if (result is List<ConnectivityResult>) {
      if (result.isEmpty) {
        return true;
      }
      return result.every((item) => item == ConnectivityResult.none);
    }

    if (result is Iterable<ConnectivityResult>) {
      final values = result.toList(growable: false);
      if (values.isEmpty) {
        return true;
      }
      return values.every((item) => item == ConnectivityResult.none);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (!_offline) {
      return const SizedBox.shrink();
    }

    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      color: LexiColors.brandBlack,
      padding: EdgeInsets.fromLTRB(12, topInset + 8, 12, 8),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              '\u0644\u0627 \u064a\u0648\u062c\u062f \u0627\u062a\u0635\u0627\u0644 \u0628\u0627\u0644\u0625\u0646\u062a\u0631\u0646\u062a\u060c \u064a\u062a\u0645 \u0639\u0631\u0636 \u0627\u0644\u0628\u064a\u0627\u0646\u0627\u062a \u0627\u0644\u0645\u062d\u0641\u0648\u0638\u0629.',
              style: TextStyle(
                color: LexiColors.brandWhite,
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (widget.onRetry != null)
            TextButton(
              onPressed: widget.onRetry,
              style: TextButton.styleFrom(
                foregroundColor: LexiColors.brandPrimary,
                textStyle: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(context.l10n.commonRetry),
            ),
        ],
      ),
    );
  }
}
