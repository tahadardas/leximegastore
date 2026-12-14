import '../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.controlPanel)),
      body: Center(child: Text(context.l10n.adminPage)),
    );
  }
}
