import '../../../../../design_system/lexi_tokens.dart';
import '../../../../../l10n/l10n_global.dart';
import '../../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../shared/ui/lexi_alert.dart';
import '../../../../../ui/widgets/lexi_safe_bottom.dart' show LexiSafeBottom;
import '../../domain/entities/admin_home_section.dart';
import '../../domain/entities/admin_merch_category.dart';
import '../controllers/admin_home_sections_controller.dart';
import '../controllers/admin_merch_categories_controller.dart';

import 'admin_home_section_items_page.dart';

class AdminHomeSectionsPage extends ConsumerStatefulWidget {
  const AdminHomeSectionsPage({super.key});

  @override
  ConsumerState<AdminHomeSectionsPage> createState() =>
      _AdminHomeSectionsPageState();
}

class _AdminHomeSectionsPageState extends ConsumerState<AdminHomeSectionsPage> {
  List<AdminHomeSection> _sections = const [];

  static Map<String, String> get _types => _kHomeSectionTypes;

  @override
  Widget build(BuildContext context) {
    final sectionsAsync = ref.watch(adminHomeSectionsControllerProvider);

    return Scaffold(
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'sections_save',
            onPressed: _sections.isEmpty ? null : _saveReorder,
            child: const Icon(Icons.save_outlined),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            onPressed: _showAddSectionSheet,
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: sectionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.couldNotLoadTheSections),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => ref
                    .read(adminHomeSectionsControllerProvider.notifier)
                    .refresh(),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
        data: (sections) {
          if (_sections.isEmpty || _sections.length != sections.length) {
            _sections = List<AdminHomeSection>.from(sections);
          }

          if (_sections.isEmpty) {
            return Center(child: Text(context.l10n.thereAreNoSectionsYet));
          }

          return ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _sections.length,
            onReorderItem: (oldIndex, newIndex) {
              setState(() {
                final section = _sections.removeAt(oldIndex);
                _sections.insert(newIndex, section);
                _sections = List.generate(
                  _sections.length,
                  (index) => _sections[index].copyWith(sortOrder: index + 1),
                );
              });
            },
            itemBuilder: (context, index) {
              final section = _sections[index];
              return Card(
                key: ValueKey('section-${section.id}'),
                child: ListTile(
                  title: Text(section.titleAr),
                  subtitle: Text(
                    context.l10n.items(
                      _types[section.type] ?? section.type,
                      section.itemsCount,
                    ),
                  ),
                  trailing: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: section.isActive,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (value) async {
                          await ref
                              .read(
                                adminHomeSectionsControllerProvider.notifier,
                              )
                              .toggleActive(section, value);
                          if (!mounted) return;
                          setState(() => _sections = const []);
                        },
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 36,
                          height: 36,
                        ),
                        visualDensity: VisualDensity.compact,
                        tooltip: context.l10n.manageItems,
                        icon: const Icon(Icons.view_list_outlined, size: 20),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  AdminHomeSectionItemsPage(section: section),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 36,
                          height: 36,
                        ),
                        visualDensity: VisualDensity.compact,
                        tooltip: context.l10n.commonDeleteWord,
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () => _deleteSection(section.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddSectionSheet() async {
    final request = await showModalBottomSheet<_CreateHomeSectionRequest>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final categories =
            ref.read(adminMerchCategoriesControllerProvider).valueOrNull ??
            const [];
        return _AddSectionSheetContent(categories: categories);
      },
    );

    if (request == null || !mounted) return;

    await LexiAlert.loading(
      context,
      text:
          '\u062c\u0627\u0631\u064a \u0625\u0646\u0634\u0627\u0621 \u0627\u0644\u0642\u0633\u0645...',
    );
    var created = false;
    try {
      await ref
          .read(adminHomeSectionsControllerProvider.notifier)
          .create(
            titleAr: request.titleAr,
            type: request.type,
            termId: request.termId,
            isActive: request.isActive,
            subtitleAr: request.subtitleAr,
            layout: request.layout,
            showViewAll: request.showViewAll,
            viewAllUrl: request.viewAllUrl,
            icon: request.icon,
            backgroundColor: request.backgroundColor,
            accentColor: request.accentColor,
          );
      created = true;
    } catch (_) {
    } finally {
      if (mounted) {
        await LexiAlert.dismiss(context);
      }
    }

    if (!mounted) return;
    if (created) {
      await LexiAlert.success(
        context,
        text:
            '\u062a\u0645 \u0625\u0646\u0634\u0627\u0621 \u0627\u0644\u0642\u0633\u0645 \u0628\u0646\u062c\u0627\u062d.',
      );
      setState(() => _sections = const []);
      return;
    }

    await LexiAlert.error(
      context,
      text:
          '\u062a\u0639\u0630\u0631 \u0625\u0646\u0634\u0627\u0621 \u0627\u0644\u0642\u0633\u0645 \u062d\u0627\u0644\u064a\u0627\u064b.',
    );
  }

  Future<void> _saveReorder() async {
    await LexiAlert.loading(context, text: context.l10n.savingSectionOrder);
    var saved = false;
    try {
      await ref
          .read(adminHomeSectionsControllerProvider.notifier)
          .saveReorder(_sections);
      saved = true;
    } catch (_) {
    } finally {
      if (mounted) {
        await LexiAlert.dismiss(context);
      }
    }

    if (!mounted) return;
    if (saved) {
      await LexiAlert.success(context, text: context.l10n.sectionOrderSaved);
    } else {
      await LexiAlert.error(
        context,
        text: context.l10n.couldNotSaveTheSectionOrder,
      );
    }
  }

  Future<void> _deleteSection(int id) async {
    await LexiAlert.confirm(
      context,
      title: context.l10n.deleteSection,
      text: context.l10n.permanentlyDeleteThisSection,
      onConfirm: () async {
        await LexiAlert.loading(context, text: context.l10n.deleting);
        var deleted = false;
        try {
          await ref
              .read(adminHomeSectionsControllerProvider.notifier)
              .deleteSection(id);
          deleted = true;
        } catch (_) {
        } finally {
          if (mounted) {
            await LexiAlert.dismiss(context);
          }
        }

        if (!mounted) return;
        if (deleted) {
          await LexiAlert.success(context, text: context.l10n.sectionDeleted);
          setState(() => _sections = const []);
        } else {
          await LexiAlert.error(
            context,
            text: context.l10n.couldNotDeleteTheSection,
          );
        }
      },
    );
  }
}

class _CreateHomeSectionRequest {
  final String titleAr;
  final String type;
  final int? termId;
  final bool isActive;
  final String subtitleAr;
  final String layout;
  final bool showViewAll;
  final String viewAllUrl;
  final String icon;
  final String backgroundColor;
  final String accentColor;

  const _CreateHomeSectionRequest({
    required this.titleAr,
    required this.type,
    required this.termId,
    required this.isActive,
    required this.subtitleAr,
    required this.layout,
    required this.showViewAll,
    required this.viewAllUrl,
    required this.icon,
    required this.backgroundColor,
    required this.accentColor,
  });
}

Map<String, String> get _kHomeSectionTypes => {
  'hero_banner': appL10n.mainBanner,
  'manual_products': appL10n.manual,
  'category': appL10n.category,
  'on_sale': appL10n.offers,
  'newest': appL10n.sortNewest,
  'top_rated': appL10n.sortTopRated,
  'flash_deals': appL10n.quickDeals,
  'product_discovery_tabs': appL10n.productPicks,
};

class _AddSectionSheetContent extends StatefulWidget {
  final List<AdminMerchCategory> categories;
  const _AddSectionSheetContent({required this.categories});

  @override
  State<_AddSectionSheetContent> createState() =>
      _AddSectionSheetContentState();
}

Map<String, String> get _kLayoutTypes => {
  'horizontal_rail': appL10n.horizontalProductSlider,
  'circle_navigation_tabs': appL10n.navigationCircles,
  'banner_carousel': appL10n.bannerSlider,
  'compact_grid': appL10n.compactGrid,
};

class _AddSectionSheetContentState extends State<_AddSectionSheetContent> {
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _viewAllUrlController = TextEditingController();
  final _iconController = TextEditingController();
  final _bgColorController = TextEditingController();
  final _accentColorController = TextEditingController();
  String _type = 'manual_products';
  String _layout = 'horizontal_rail';
  int? _termId;
  bool _isActive = true;
  bool _showViewAll = false;
  String? _validationMessage;

  bool _isValidHexColor(String hex) {
    final clean = hex.trim();
    if (clean.isEmpty) return true;
    final reg = RegExp(r'^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$');
    return reg.hasMatch(clean);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _viewAllUrlController.dispose();
    _iconController.dispose();
    _bgColorController.dispose();
    _accentColorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsetsBottom = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsetsBottom),
        child: LexiSafeBottom(
          keyboardAware: false,
          child: Container(
            decoration: BoxDecoration(
              color: LexiColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText:
                          '\u0639\u0646\u0648\u0627\u0646 \u0627\u0644\u0642\u0633\u0645',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _subtitleController,
                    decoration: const InputDecoration(
                      labelText:
                          '\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0627\u0644\u0641\u0631\u0639\u064a (\u0627\u062e\u062a\u064a\u0627\u0631\u064a)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(
                      labelText: '\u0627\u0644\u0646\u0648\u0639',
                      border: OutlineInputBorder(),
                    ),
                    items: _kHomeSectionTypes.entries
                        .map(
                          (entry) => DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _validationMessage = null;
                        _type = value;
                        if (_type != 'category') {
                          _termId = null;
                        }
                        if (_type == 'product_discovery_tabs') {
                          _layout = 'circle_navigation_tabs';
                        } else {
                          _layout = 'horizontal_rail';
                        }
                      });
                    },
                  ),
                  if (_type == 'category') ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      initialValue: _termId,
                      decoration: const InputDecoration(
                        labelText:
                            '\u0627\u062e\u062a\u0631 \u0627\u0644\u062a\u0635\u0646\u064a\u0641',
                        border: OutlineInputBorder(),
                      ),
                      items: widget.categories
                          .map(
                            (item) => DropdownMenuItem<int>(
                              value: item.id,
                              child: Text(item.hierarchyLabel),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _validationMessage = null;
                          _termId = value;
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey(_layout),
                    initialValue: _layout,
                    decoration: const InputDecoration(
                      labelText:
                          '\u0646\u0645\u0637 \u0627\u0644\u0639\u0631\u0636',
                      border: OutlineInputBorder(),
                    ),
                    items: _kLayoutTypes.entries
                        .map(
                          (entry) => DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _layout = value);
                    },
                  ),
                  if (_validationMessage != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        _validationMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: _isActive,
                    onChanged: (value) => setState(() => _isActive = value),
                    title: const Text('\u0646\u0634\u0637'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: _showViewAll,
                    onChanged: (value) => setState(() => _showViewAll = value),
                    title: const Text(
                      '\u0625\u0638\u0647\u0627\u0631 \u0632\u0631 \u0639\u0631\u0636 \u0627\u0644\u0643\u0644',
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_showViewAll) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _viewAllUrlController,
                      decoration: const InputDecoration(
                        labelText:
                            '\u0631\u0627\u0628\u0637 \u0639\u0631\u0636 \u0627\u0644\u0643\u0644',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _iconController,
                          decoration: const InputDecoration(
                            labelText:
                                '\u0623\u064a\u0642\u0648\u0646\u0629 (\u0627\u062e\u062a\u064a\u0627\u0631\u064a)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _bgColorController,
                          decoration: const InputDecoration(
                            labelText:
                                '\u0644\u0648\u0646 \u0627\u0644\u062e\u0644\u0641\u064a\u0629 (hex)',
                            hintText: '#F8F8F8',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _accentColorController,
                          decoration: const InputDecoration(
                            labelText:
                                '\u0644\u0648\u0646 \u0627\u0644\u062a\u0645\u064a\u064a\u0632 (hex)',
                            hintText: '#FACB21',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('\u0625\u0644\u063a\u0627\u0621'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final title = _titleController.text.trim();
                            if (title.isEmpty) {
                              setState(() {
                                _validationMessage =
                                    '\u064a\u0631\u062c\u0649 \u0625\u062f\u062e\u0627\u0644 \u0639\u0646\u0648\u0627\u0646 \u0627\u0644\u0642\u0633\u0645.';
                              });
                              return;
                            }
                            if (_type == 'category' && _termId == null) {
                              setState(() {
                                _validationMessage =
                                    '\u064a\u0631\u062c\u0649 \u0627\u062e\u062a\u064a\u0627\u0631 \u062a\u0635\u0646\u064a\u0641.';
                              });
                              return;
                            }

                            // Color validation:
                            final bg = _bgColorController.text.trim();
                            if (bg.isNotEmpty && !_isValidHexColor(bg)) {
                              setState(() {
                                _validationMessage =
                                    context.l10n.invalidBackgroundColorUseAHex;
                              });
                              return;
                            }
                            final accent = _accentColorController.text.trim();
                            if (accent.isNotEmpty &&
                                !_isValidHexColor(accent)) {
                              setState(() {
                                _validationMessage =
                                    context.l10n.invalidAccentColorUseAHex;
                              });
                              return;
                            }

                            Navigator.of(context).pop(
                              _CreateHomeSectionRequest(
                                titleAr: title,
                                type: _type,
                                termId: _termId,
                                isActive: _isActive,
                                subtitleAr: _subtitleController.text.trim(),
                                layout: _layout,
                                showViewAll: _showViewAll,
                                viewAllUrl: _viewAllUrlController.text.trim(),
                                icon: _iconController.text.trim(),
                                backgroundColor: _bgColorController.text.trim(),
                                accentColor: _accentColorController.text.trim(),
                              ),
                            );
                          },
                          child: const Text('\u0625\u0636\u0627\u0641\u0629'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
