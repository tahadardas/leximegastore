import '../../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/errors/app_failure.dart';
import '../../../../../design_system/lexi_tokens.dart';
import '../../../../../shared/ui/lexi_alert.dart';
import '../../../../../ui/widgets/lexi_safe_bottom.dart';
import '../../../../support/data/support_api.dart';
import '../../../../support/domain/entities/support_attachment.dart';
import '../../../../support/domain/entities/support_message.dart';
import '../../../../support/domain/entities/support_ticket.dart';

class AdminSupportTicketPage extends ConsumerStatefulWidget {
  final int ticketId;

  const AdminSupportTicketPage({super.key, required this.ticketId});

  @override
  ConsumerState<AdminSupportTicketPage> createState() =>
      _AdminSupportTicketPageState();
}

class _AdminSupportTicketPageState
    extends ConsumerState<AdminSupportTicketPage> {
  final TextEditingController _replyController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _assignController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  bool _loading = true;
  bool _sending = false;
  bool _saving = false;
  bool _savingNote = false;

  String _status = '';
  String _priority = '';
  String _category = '';

  List<String> _cannedReplies = const [];
  SupportTicket? _ticket;
  List<SupportMessage> _messages = const [];
  List<SupportAttachment> _attachments = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _replyController.dispose();
    _noteController.dispose();
    _assignController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(supportApiProvider);
      final details = await api.getAdminTicketDetails(widget.ticketId);
      List<String> canned = const [];
      try {
        canned = await api.getCannedReplies();
      } catch (_) {
        canned = const [];
      }

      if (!mounted) return;
      setState(() {
        _ticket = details.ticket;
        _messages = details.messages;
        _attachments = details.attachments;
        _cannedReplies = canned;
        _status = details.ticket.status;
        _priority = details.ticket.priority;
        _category = details.ticket.category;
        _assignController.text =
            (details.ticket.assignedUserId != null &&
                details.ticket.assignedUserId! > 0)
            ? details.ticket.assignedUserId.toString()
            : '';
        _tagsController.text = details.ticket.tags.join(', ');
      });
    } catch (e) {
      if (!mounted) return;
      await LexiAlert.error(
        context,
        text: _safeError(e, context.l10n.ticketLoadFailed),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _sendReply({bool asNote = false}) async {
    final text = _replyController.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      await ref
          .read(supportApiProvider)
          .adminReply(ticketId: widget.ticketId, message: text, asNote: asNote);

      _replyController.clear();
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        lexiFloatingSnackBar(
          context,
          content: Text(
            asNote ? context.l10n.noteSaved : context.l10n.replySent,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      await LexiAlert.error(
        context,
        text: _safeError(e, context.l10n.couldNotSendTheReply),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _saveChanges() async {
    if (_saving) return;

    setState(() => _saving = true);
    try {
      final api = ref.read(supportApiProvider);
      await api.adminUpdateTicket(
        ticketId: widget.ticketId,
        status: _status,
        priority: _priority,
        category: _category,
        tags: _tagsController.text.trim(),
      );

      final assignId = int.tryParse(_assignController.text.trim()) ?? 0;
      await api.adminAssign(
        ticketId: widget.ticketId,
        assignedUserId: assignId,
      );

      if (!mounted) return;
      await LexiAlert.success(context, text: context.l10n.changesSaved);
      await _load();
    } catch (e) {
      if (!mounted) return;
      await LexiAlert.error(
        context,
        text: _safeError(e, context.l10n.couldNotSaveTheChanges),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addInternalNote() async {
    final note = _noteController.text.trim();
    if (note.isEmpty || _savingNote) return;

    setState(() => _savingNote = true);
    try {
      await ref
          .read(supportApiProvider)
          .adminNote(ticketId: widget.ticketId, note: note);
      _noteController.clear();
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        lexiFloatingSnackBar(
          context,
          content: Text(context.l10n.internalNoteSaved),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      await LexiAlert.error(
        context,
        text: _safeError(e, context.l10n.couldNotSaveTheNote),
      );
    } finally {
      if (mounted) setState(() => _savingNote = false);
    }
  }

  Future<void> _closeTicket() async {
    bool confirmed = false;
    await LexiAlert.confirm(
      context,
      title: context.l10n.ticketClose,
      text: context.l10n.closeThisTicket,
      confirmText: context.l10n.commonClose,
      cancelText: context.l10n.commonCancel,
      onConfirm: () => confirmed = true,
    );
    if (!confirmed) return;

    try {
      await ref
          .read(supportApiProvider)
          .adminUpdateTicket(ticketId: widget.ticketId, status: 'closed');
      if (!mounted) return;
      await LexiAlert.success(context, text: context.l10n.ticketClosed);
      await _load();
    } catch (e) {
      if (!mounted) return;
      await LexiAlert.error(
        context,
        text: _safeError(e, context.l10n.couldNotCloseTheTicket),
      );
    }
  }

  String _safeError(Object e, String fallback) {
    if (e is AppFailure) return e.message;
    return fallback;
  }

  List<SupportAttachment> _attachmentsForMessage(int messageId) {
    return _attachments.where((a) => a.messageId == messageId).toList();
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _ticket;

    return Scaffold(
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'ticket_refresh',
        onPressed: _loading ? null : _load,
        child: const Icon(Icons.refresh),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ticket == null
          ? Center(child: Text(context.l10n.ticketDataLoadFailed))
          : ListView(
              padding: const EdgeInsets.all(LexiSpacing.md),
              children: [
                _ticketHeader(ticket),
                const SizedBox(height: 10),
                _controlsCard(),
                const SizedBox(height: 10),
                _replyCard(),
                const SizedBox(height: 10),
                _internalNotesCard(),
                const SizedBox(height: 10),
                Text(
                  context.l10n.conversation,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._messages.map((m) {
                  final files = _attachmentsForMessage(m.id);
                  return _adminMessageItem(m, files);
                }),
              ],
            ),
    );
  }

  Widget _ticketHeader(SupportTicket ticket) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ticket.subject,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('${ticket.name} • ${ticket.phone}'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(ticket.statusLabelAr),
                _chip(ticket.priorityLabelAr),
                _chip(ticket.categoryLabelAr),
                if (ticket.firstResponseOverdue || ticket.resolutionOverdue)
                  _chip(context.l10n.slaAlert, color: Colors.red.shade100),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _closeTicket,
              icon: const Icon(Icons.lock_outline),
              label: Text(context.l10n.ticketClose),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                context.l10n.quickActions,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _drop(
                  title: context.l10n.status2,
                  value: _status,
                  items: [
                    ('open', context.l10n.open),
                    ('pending_admin', context.l10n.awaitingSupport),
                    ('pending_customer', context.l10n.awaitingCustomer),
                    ('in_progress', context.l10n.orderStatusProcessing),
                    ('resolved', context.l10n.resolved),
                    ('closed', context.l10n.closed),
                  ],
                  onChanged: (v) => setState(() => _status = v),
                ),
                _drop(
                  title: context.l10n.ticketPriority,
                  value: _priority,
                  items: [
                    ('low', context.l10n.ticketPriLow),
                    ('medium', context.l10n.ticketPriMedium),
                    ('high', context.l10n.ticketPriHigh),
                    ('urgent', context.l10n.ticketPriUrgent),
                  ],
                  onChanged: (v) => setState(() => _priority = v),
                ),
                _drop(
                  title: context.l10n.ticketCategory,
                  value: _category,
                  items: [
                    ('shipping', context.l10n.ticketCatShipping),
                    ('payment', context.l10n.ticketCatPayment),
                    ('product', context.l10n.searchProducts),
                    ('technical', context.l10n.technical),
                    ('other', context.l10n.ticketCatOther),
                  ],
                  onChanged: (v) => setState(() => _category = v),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _assignController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.l10n.assignStaffMemberUserId,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _tagsController,
              decoration: InputDecoration(
                labelText: context.l10n.tagsCommaSeparated,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _saveChanges,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(context.l10n.profileSaveChanges),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _replyCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.replyToTheCustomer,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: null,
              hint: Text(context.l10n.chooseASavedReply),
              items: _cannedReplies
                  .map(
                    (e) => DropdownMenuItem<String>(
                      value: e,
                      child: Text(
                        e,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v == null || v.trim().isEmpty) return;
                _replyController.text = v;
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _replyController,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: context.l10n.writeYourReplyHere,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _sending
                        ? null
                        : () => _sendReply(asNote: false),
                    icon: _sending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_outlined),
                    label: Text(context.l10n.sendReply),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _sending ? null : () => _sendReply(asNote: true),
                    icon: const Icon(Icons.note_add_outlined),
                    label: Text(context.l10n.sendAsNote),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _internalNotesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.internalNotes,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: context.l10n.addAnInternalNoteTheCustomer,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _savingNote ? null : _addInternalNote,
              icon: _savingNote
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.post_add_outlined),
              label: Text(context.l10n.saveNote),
            ),
          ],
        ),
      ),
    );
  }

  Widget _adminMessageItem(
    SupportMessage message,
    List<SupportAttachment> files,
  ) {
    final isInternal = message.isInternal;
    final senderLabel = switch (message.senderType) {
      'customer' => context.l10n.customer,
      'agent' => context.l10n.profileSupport,
      _ => isInternal ? context.l10n.internalNote : context.l10n.system,
    };

    return Card(
      color: isInternal ? Colors.orange.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  senderLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(message.createdAt, style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 6),
            Text(message.message),
            if (files.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: files
                    .map(
                      (a) => OutlinedButton.icon(
                        onPressed: () async {
                          final uri = Uri.tryParse(a.url);
                          if (uri == null) return;
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        },
                        icon: Icon(
                          a.mimeType.contains('pdf')
                              ? Icons.picture_as_pdf_outlined
                              : Icons.image_outlined,
                          size: 18,
                        ),
                        label: Text(
                          a.mimeType.contains('pdf')
                              ? 'PDF'
                              : context.l10n.image,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _drop({
    required String title,
    required String value,
    required List<(String, String)> items,
    required ValueChanged<String> onChanged,
  }) {
    return SizedBox(
      width: 220,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: title),
        items: items
            .map(
              (e) => DropdownMenuItem<String>(value: e.$1, child: Text(e.$2)),
            )
            .toList(),
        onChanged: (v) {
          if (v == null) return;
          onChanged(v);
        },
      ),
    );
  }

  Widget _chip(String text, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color ?? LexiColors.neutral200,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}
