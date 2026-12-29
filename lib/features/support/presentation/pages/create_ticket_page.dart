import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/repositories/support_repository_impl.dart';
import '../controllers/support_controller.dart';
import '../../../../l10n/l10n.dart';

class CreateTicketPage extends ConsumerStatefulWidget {
  const CreateTicketPage({super.key});

  @override
  ConsumerState<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends ConsumerState<CreateTicketPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedPriority = 'medium';
  String _selectedCategory = 'other';
  bool _isLoading = false;

  List<Map<String, String>> get _categories => [
    {'value': 'general', 'label': context.l10n.ticketCatGeneral},
    {'value': 'technical', 'label': context.l10n.ticketCatTechnical},
    {'value': 'billing', 'label': context.l10n.ticketCatBilling},
    {'value': 'orders', 'label': context.l10n.ticketCatOrders},
    {'value': 'other', 'label': context.l10n.ticketCatOther},
  ];

  List<Map<String, String>> get _priorities => [
    {'value': 'low', 'label': context.l10n.ticketPriLow},
    {'value': 'medium', 'label': context.l10n.ticketPriMedium},
    {'value': 'high', 'label': context.l10n.ticketPriHigh},
    {'value': 'urgent', 'label': context.l10n.ticketPriUrgent},
  ];

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(supportRepositoryProvider);
      final result = await repository.createTicket({
        'name': 'User', // Placeholder, backend uses current user
        'subject': _subjectController.text,
        'message': _messageController.text,
        'priority': _selectedPriority,
        'category': _selectedCategory,
      });

      if (!mounted) return;

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message),
              backgroundColor: Colors.red,
            ),
          );
        },
        (ticket) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.ticketCreated),
              backgroundColor: Colors.green,
            ),
          );
          ref.invalidate(supportControllerProvider);
          context.pushReplacement(
            '/support/tickets/${ticket.id}/chat',
            extra: ticket.chatToken,
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.errorUnexpectedShort),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.supportCreateNewTicket)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _subjectController,
                label: context.l10n.ticketSubject,
                hint: context.l10n.ticketSubjectHint,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.ticketSubjectRequiredPlease;
                  }
                  if (value.length < 3) {
                    return context.l10n.ticketSubjectShort;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: context.l10n.ticketCategory,
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category['value'],
                    child: Text(category['label']!),
                  );
                }).toList(),
                onChanged: (value) =>
                    setState(() => _selectedCategory = value!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedPriority,
                decoration: InputDecoration(
                  labelText: context.l10n.ticketPriority,
                  border: OutlineInputBorder(),
                ),
                items: _priorities.map((priority) {
                  return DropdownMenuItem(
                    value: priority['value'],
                    child: Text(priority['label']!),
                  );
                }).toList(),
                onChanged: (value) =>
                    setState(() => _selectedPriority = value!),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _messageController,
                label: context.l10n.ticketDetails,
                hint: context.l10n.ticketDetailsHint2,
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.ticketDetailsRequired;
                  }
                  if (value.length < 10) {
                    return context.l10n.ticketDetailsMoreDetail;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              AppButton(
                label: context.l10n.ticketCreateAction,
                onPressed: _isLoading ? null : _submitTicket,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
