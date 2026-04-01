import 'dart:async';
import 'dart:io';

import 'package:feature_catalog/src/domain/usecases/create_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_complements_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_complement_use_case.dart';
import 'package:feature_catalog/src/presentation/bloc/category_bloc.dart';
import 'package:feature_catalog/src/presentation/bloc/category_event.dart';
import 'package:feature_catalog/src/presentation/bloc/category_state.dart';
import 'package:feature_catalog/src/presentation/bloc/product_bloc.dart';
import 'package:feature_catalog/src/presentation/bloc/product_event.dart';
import 'package:feature_catalog/src/presentation/bloc/product_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Main catalog management page with tabs for Categories and Products.
///
/// This is a tablet-first POS management screen that allows staff to
/// create, edit, and delete categories and products.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CategoryBloc, CategoryState>(
          // When categories change after a delete, refresh products so that
          // products whose category was removed show correctly.
          listenWhen: (previous, current) =>
              previous.isLoading && current.status == CategoryStatus.success,
          listener: (context, state) {
            context.read<ProductBloc>().add(const ProductsRefreshRequested());
          },
        ),
        BlocListener<CategoryBloc, CategoryState>(
          listenWhen: (prev, curr) =>
              curr.lastAction != null && prev.lastAction == null,
          listener: (context, state) {
            final l10n = context.l10n;
            final message = switch (state.lastAction!) {
              CatalogAction.created => l10n.catalogCategoryCreated,
              CatalogAction.updated => l10n.catalogCategoryUpdated,
              CatalogAction.deleted => l10n.catalogCategoryDeleted,
            };
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            );
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.catalogTitle),
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(
                icon: const Icon(Icons.category),
                text: context.l10n.catalogTabCategories,
              ),
              Tab(
                icon: const Icon(Icons.inventory_2),
                text: context.l10n.catalogTabProducts,
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: const [
            _CategoriesTab(),
            _ProductsTab(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Categories Tab
// ---------------------------------------------------------------------------

class _CategoriesTab extends StatelessWidget {
  const _CategoriesTab();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, state) {
            if (state.isLoading && state.categories.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.hasFailure && state.categories.isEmpty) {
              return _ErrorView(message: state.failure!.message);
            }
            if (state.categories.isEmpty) {
              return _EmptyView(
                icon: Icons.category_outlined,
                message: context.l10n.catalogCategoriesEmpty,
              );
            }
            return _CategoryGrid(categories: state.categories);
          },
        ),
        Positioned(
          right: 24,
          bottom: 24,
          child: FloatingActionButton.extended(
            heroTag: 'fab_categories',
            onPressed: () => _showCategoryDialog(context),
            icon: const Icon(Icons.add),
            label: Text(context.l10n.catalogAddCategory),
          ),
        ),
      ],
    );
  }

  void _showCategoryDialog(BuildContext context) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<CategoryBloc>(),
          child: const _CategoryFormDialog(),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _CategoryCard(category: category);
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final categoryColor = Color(category.color);
    // Choose white or black text depending on luminance for readability.
    final onColor = categoryColor.computeLuminance() > 0.4
        ? Colors.black87
        : Colors.white;
    final hasImage = category.imagePath != null &&
        File(category.imagePath!).existsSync();

    return Dismissible(
      key: ValueKey(category.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDeleteCategory(context, category),
      child: GestureDetector(
        onTap: () => _showEditDialog(context),
        child: Card(
          elevation: 2,
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              color: categoryColor,
              image: hasImage
                  ? DecorationImage(
                      image: FileImage(File(category.imagePath!)),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        categoryColor.withValues(alpha: 0.4),
                        BlendMode.srcOver,
                      ),
                    )
                  : null,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(8),
            child: Text(
              category.name.value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: onColor,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDeleteCategory(
    BuildContext context,
    Category category,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          context.l10n.catalogDeleteCategoryConfirm(category.name.value),
        ),
        content: Text(
          context.l10n.catalogDeleteCategoryQuestion,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<CategoryBloc>().add(
                    CategoryDeleteRequested(
                      categoryId: category.id,
                      deleteProducts: false,
                    ),
                  );
              Navigator.of(dialogContext).pop(false);
            },
            child: Text(context.l10n.catalogRemoveCategoryOnly),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              context.read<CategoryBloc>().add(
                    CategoryDeleteRequested(
                      categoryId: category.id,
                      deleteProducts: true,
                    ),
                  );
              Navigator.of(dialogContext).pop(false);
            },
            child: Text(context.l10n.catalogRemoveCategoryAndProducts),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<CategoryBloc>(),
          child: _CategoryFormDialog(existing: category),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Category Form Dialog (shared between create and edit)
// ---------------------------------------------------------------------------

/// Preset palette of colours for categories.
const List<Color> _kCategoryColors = [
  Color(0xFFE53935), // red
  Color(0xFFD81B60), // pink
  Color(0xFF8E24AA), // purple
  Color(0xFF3949AB), // indigo
  Color(0xFF1E88E5), // blue
  Color(0xFF00ACC1), // cyan
  Color(0xFF00897B), // teal
  Color(0xFF43A047), // green
  Color(0xFFC0CA33), // lime
  Color(0xFFFB8C00), // orange
  Color(0xFF6D4C41), // brown
  Color(0xFF546E7A), // blue-grey
];

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({this.existing});

  /// When non-null this dialog is in edit mode.
  final Category? existing;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late Color _selectedColor;
  String? _imagePath;

  // Complements state (only used in edit mode)
  List<Complement> _complements = [];
  bool _complementsLoading = false;
  bool _complementsExpanded = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name.value ?? '');
    _selectedColor = widget.existing != null
        ? Color(widget.existing!.color)
        : _kCategoryColors.first;
    _imagePath = widget.existing?.imagePath;

    if (_isEditing) {
      _loadComplements();
    }
  }

  Future<void> _loadComplements() async {
    setState(() => _complementsLoading = true);
    final result = await GetIt.instance<GetComplementsUseCase>().execute(
      GetComplementsParams(categoryId: widget.existing!.id),
    );
    if (!mounted) return;
    setState(() {
      _complementsLoading = false;
      result.fold(
        (_) => _complements = [],
        (list) => _complements = list,
      );
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<CategoryBloc>();
    if (_isEditing) {
      bloc.add(
        CategoryUpdateRequested(
          id: widget.existing!.id,
          name: _nameCtrl.text.trim(),
          color: _selectedColor.toARGB32(),
          imagePath: _imagePath,
        ),
      );
    } else {
      bloc.add(
        CategoryCreateRequested(
          name: _nameCtrl.text.trim(),
          color: _selectedColor.toARGB32(),
          imagePath: _imagePath,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(
        _isEditing
            ? context.l10n.catalogEditCategory
            : context.l10n.catalogNewCategory,
      ),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: _ImagePickerAvatar(
                    imagePath: _imagePath,
                    onImagePicked: (path) =>
                        setState(() => _imagePath = path),
                    backgroundColor: _selectedColor,
                  ),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  controller: _nameCtrl,
                  autofocus: true,
                  label: context.l10n.catalogFieldCategoryName,
                  hintText: context.l10n.hintCategoryName,
                  prefixIcon: Icons.label_outline,
                  validator: (String? v) =>
                      validateRequired(
                        v,
                        errorMessage:
                            context.l10n.catalogValidationNameRequired,
                      ) ??
                      validateMaxLength(
                        v,
                        max: 50,
                        errorMessage: context.l10n.validationMaxLength('50'),
                      ),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 20),
                Text(
                  context.l10n.catalogColor,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _kCategoryColors.map((color) {
                    final isSelected =
                        color.toARGB32() == _selectedColor.toARGB32();
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: theme.colorScheme.onSurface,
                                  width: 3,
                                )
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.6),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                size: 18,
                                color: color.computeLuminance() > 0.4
                                    ? Colors.black87
                                    : Colors.white,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                // Preview
                Row(
                  children: [
                    Text(
                      context.l10n.catalogPreview,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _nameCtrl.text.trim().isEmpty
                            ? context.l10n.catalogCategoryPreview
                            : _nameCtrl.text.trim(),
                        style: TextStyle(
                          color: _selectedColor.computeLuminance() > 0.4
                              ? Colors.black87
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                // --- Complements section (edit mode only) ---
                if (_isEditing) ...[
                  const SizedBox(height: 24),
                  const Divider(),
                  _ComplementsSection(
                    complements: _complements,
                    loading: _complementsLoading,
                    expanded: _complementsExpanded,
                    onToggleExpanded: () => setState(
                      () => _complementsExpanded = !_complementsExpanded,
                    ),
                    onAdd: _showComplementForm,
                    onEdit: (c) => _showComplementForm(existing: c),
                    onDelete: _deleteComplement,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            _isEditing ? context.l10n.save : context.l10n.create,
          ),
        ),
      ],
    );
  }

  Future<void> _showComplementForm({Complement? existing}) async {
    final result = await showDialog<_ComplementFormResult>(
      context: context,
      builder: (_) => _ComplementFormDialog(existing: existing),
    );
    if (result == null || !mounted) return;

    if (existing != null) {
      await GetIt.instance<UpdateComplementUseCase>().execute(
        existing.copyWith(
          name: ComplementName.fromTrusted(result.name),
          ticketName: result.ticketName,
          price: Money.fromTrusted(result.price),
        ),
      );
    } else {
      await GetIt.instance<CreateComplementUseCase>().execute(
        CreateComplementParams(
          name: result.name,
          ticketName: result.ticketName,
          price: result.price,
          categoryId: widget.existing!.id,
          sortOrder: _complements.length,
        ),
      );
    }
    if (mounted) await _loadComplements();
  }

  Future<void> _deleteComplement(Complement complement) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          context.l10n.catalogComplementDeleteConfirm(complement.name.value),
        ),
        content: Text(context.l10n.actionCannotBeUndone),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await GetIt.instance<DeleteComplementUseCase>().execute(complement.id);
    if (mounted) await _loadComplements();
  }
}

// ---------------------------------------------------------------------------
// Complements Section (collapsible, inside category form dialog)
// ---------------------------------------------------------------------------

class _ComplementsSection extends StatelessWidget {
  const _ComplementsSection({
    required this.complements,
    required this.loading,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Complement> complements;
  final bool loading;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onAdd;
  final ValueChanged<Complement> onEdit;
  final ValueChanged<Complement> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggleExpanded,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(
                  expanded
                      ? Icons.expand_less
                      : Icons.expand_more,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.catalogComplementsTitle,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(width: 8),
                if (loading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Text(
                    '(${complements.length})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (expanded) ...[
          if (complements.isEmpty && !loading)
            Padding(
              padding: const EdgeInsets.only(left: 24, bottom: 8),
              child: Text(
                l10n.catalogComplementsEmpty,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            )
          else
            ...complements.map(
              (c) => _ComplementTile(
                complement: c,
                onEdit: () => onEdit(c),
                onDelete: () => onDelete(c),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.catalogComplementAdd),
            ),
          ),
        ],
      ],
    );
  }
}

class _ComplementTile extends StatelessWidget {
  const _ComplementTile({
    required this.complement,
    required this.onEdit,
    required this.onDelete,
  });

  final Complement complement;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showTicketName =
        complement.ticketName != complement.name.value;

    return InkWell(
      onTap: onEdit,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    complement.name.value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (showTicketName)
                    Text(
                      complement.ticketName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              '${complement.price.toFixedString()} \u20AC',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: 18,
                color: theme.colorScheme.error,
              ),
              onPressed: onDelete,
              visualDensity: VisualDensity.compact,
              tooltip: context.l10n.delete,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Complement Form Dialog (add / edit a single complement)
// ---------------------------------------------------------------------------

class _ComplementFormResult {
  const _ComplementFormResult({
    required this.name,
    required this.ticketName,
    required this.price,
  });

  final String name;
  final String ticketName;
  final double price;
}

class _ComplementFormDialog extends StatefulWidget {
  const _ComplementFormDialog({this.existing});

  final Complement? existing;

  @override
  State<_ComplementFormDialog> createState() => _ComplementFormDialogState();
}

class _ComplementFormDialogState extends State<_ComplementFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ticketNameCtrl;
  late final TextEditingController _priceCtrl;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(
      text: widget.existing?.name.value ?? '',
    );
    _ticketNameCtrl = TextEditingController(
      text: widget.existing != null &&
              widget.existing!.ticketName != widget.existing!.name.value
          ? widget.existing!.ticketName
          : '',
    );
    _priceCtrl = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.price.toFixedString()
          : '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ticketNameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final price =
        double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0;
    final ticketName = _ticketNameCtrl.text.trim();

    Navigator.of(context).pop(
      _ComplementFormResult(
        name: _nameCtrl.text.trim(),
        ticketName:
            ticketName.isEmpty ? _nameCtrl.text.trim() : ticketName,
        price: price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(
        _isEditing
            ? l10n.catalogComplementEdit
            : l10n.catalogComplementNew,
      ),
      content: SizedBox(
        width: 300,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MollarTextField(
                controller: _nameCtrl,
                autofocus: true,
                label: l10n.catalogComplementName,
                hintText: l10n.hintComplementName,
                prefixIcon: Icons.label_outline,
                validator: (String? v) => validateRequired(
                  v,
                  errorMessage: l10n.catalogValidationNameRequired,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              MollarTextField(
                controller: _ticketNameCtrl,
                label: l10n.catalogComplementTicketName,
                hintText: l10n.hintComplementTicketName,
                prefixIcon: Icons.receipt_outlined,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              MollarTextField(
                controller: _priceCtrl,
                label: l10n.catalogComplementPrice,
                hintText: l10n.hintComplementPrice,
                prefixIcon: Icons.euro,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: const [CurrencyInputFormatter()],
                validator: (String? v) =>
                    validateRequired(
                      v,
                      errorMessage:
                          l10n.catalogValidationPriceRequired,
                    ) ??
                    validatePositiveAmount(
                      v,
                      errorMessage:
                          l10n.catalogValidationPricePositive,
                    ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            _isEditing ? l10n.save : l10n.create,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Products Tab
// ---------------------------------------------------------------------------

class _ProductsTab extends StatefulWidget {
  const _ProductsTab();

  @override
  State<_ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<_ProductsTab> {
  String? _filterCategoryId;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductBloc, ProductState>(
      listenWhen: (prev, curr) =>
          curr.lastAction != null && prev.lastAction == null,
      listener: (context, state) {
        final l10n = context.l10n;
        final message = switch (state.lastAction!) {
          CatalogAction.created => l10n.catalogProductCreated,
          CatalogAction.updated => l10n.catalogProductUpdated,
          CatalogAction.deleted => l10n.catalogProductDeleted,
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
      child: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, productState) {
          return BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, categoryState) {
            final categories = categoryState.status == CategoryStatus.success
                ? categoryState.categories
                : <Category>[];

            if (productState.isLoading && productState.products.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (productState.hasFailure && productState.products.isEmpty) {
              return _ErrorView(message: productState.failure!.message);
            }

            final products = productState.products;
            return Stack(
              children: [
                Column(
                  children: [
                    if (categories.isNotEmpty)
                      _CategoryFilterBar(
                        categories: categories,
                        selectedId: _filterCategoryId,
                        onChanged: (id) {
                          setState(() => _filterCategoryId = id);
                          context.read<ProductBloc>().add(
                                ProductsLoadRequested(categoryId: id),
                              );
                        },
                      ),
                    Expanded(
                      child: products.isEmpty
                          ? _EmptyView(
                              icon: Icons.inventory_2_outlined,
                              message: context.l10n.catalogProductsEmpty,
                            )
                          : _ProductList(
                              products: products,
                              categories: categories,
                            ),
                    ),
                  ],
                ),
                Positioned(
                  right: 24,
                  bottom: 24,
                  child: FloatingActionButton.extended(
                    heroTag: 'fab_products',
                    onPressed: () =>
                        _showProductDialog(context, categories),
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.catalogAddProduct),
                  ),
                ),
              ],
            );
          },
        );
      },
      ),
    );
  }

  void _showProductDialog(
    BuildContext context,
    List<Category> categories,
  ) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<ProductBloc>()),
            BlocProvider.value(value: context.read<CategoryBloc>()),
          ],
          child: _ProductFormDialog(categories: categories),
        ),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: DropdownButtonFormField<String?>(
        initialValue: selectedId,
        decoration: InputDecoration(
          labelText: context.l10n.catalogFilterByCategory,
          prefixIcon: const Icon(Icons.filter_list),
          isDense: true,
        ),
        items: [
          DropdownMenuItem(
            child: Text(context.l10n.catalogAllCategories),
          ),
          ...categories.map(
            (c) => DropdownMenuItem(
              value: c.id,
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Color(c.color),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(c.name.value),
                ],
              ),
            ),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({
    required this.products,
    required this.categories,
  });

  final List<Product> products;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final product = products[index];
        return _ProductTile(product: product, categories: categories);
      },
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.categories});

  final Product product;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = categories
        .where((c) => c.id == product.categoryId)
        .firstOrNull;
    final isNarrow = MediaQuery.of(context).size.width < 600;

    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      child: Card(
        child: ListTile(
          onTap: () => _showEditDialog(context),
          onLongPress: () => _showEditDialog(context),
          leading: _buildProductAvatar(category),
          title: Text(
            product.name.value,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: isNarrow
              ? Row(
                  children: [
                    _IvaBadge(ivaType: product.ivaType),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        product.ticketName != product.name.value
                            ? context.l10n
                                .catalogTicketLabel(product.ticketName)
                            : (category?.name.value ??
                                context.l10n.catalogNoCategory),
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : Text(
                  product.ticketName != product.name.value
                      ? context.l10n.catalogTicketLabel(product.ticketName)
                      : (category?.name.value ??
                          context.l10n.catalogNoCategory),
                  style: theme.textTheme.bodySmall,
                ),
          trailing: isNarrow
              ? Text(
                  '€${product.pvp.toFixedString()}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _IvaBadge(ivaType: product.ivaType),
                    const SizedBox(width: 12),
                    Text(
                      '€${product.pvp.toFixedString()}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildProductAvatar(Category? category) {
    final hasImage =
        product.imagePath != null && File(product.imagePath!).existsSync();
    if (hasImage) {
      return CircleAvatar(
        backgroundImage: FileImage(File(product.imagePath!)),
      );
    }
    if (category != null) {
      return CircleAvatar(
        backgroundColor: Color(category.color),
        child: Text(
          product.name.value.substring(0, 1).toUpperCase(),
          style: TextStyle(
            color: Color(category.color).computeLuminance() > 0.4
                ? Colors.black87
                : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return const CircleAvatar(child: Icon(Icons.inventory_2_outlined));
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          context.l10n.catalogDeleteProductConfirm(product.name.value),
        ),
        content: Text(context.l10n.actionCannotBeUndone),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              context.read<ProductBloc>().add(
                    ProductDeleteRequested(productId: product.id),
                  );
              Navigator.of(dialogContext).pop(false);
            },
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<ProductBloc>()),
            BlocProvider.value(value: context.read<CategoryBloc>()),
          ],
          child: _ProductFormDialog(
            categories: categories,
            existing: product,
          ),
        ),
      ),
    );
  }
}

class _IvaBadge extends StatelessWidget {
  const _IvaBadge({required this.ivaType});

  final IvaType ivaType;

  String _label(BuildContext context) => switch (ivaType) {
        IvaType.general => context.l10n.catalogIvaGeneral,
        IvaType.reducido => context.l10n.catalogIvaReducido,
        IvaType.superreducido => context.l10n.catalogIvaSuperreducido,
        IvaType.exento => context.l10n.catalogIvaExento,
      };

  Color get _color => switch (ivaType) {
        IvaType.general => const Color(0xFFE53935),
        IvaType.reducido => const Color(0xFFFB8C00),
        IvaType.superreducido => const Color(0xFF43A047),
        IvaType.exento => const Color(0xFF546E7A),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withValues(alpha: 0.5)),
      ),
      child: Text(
        _label(context),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Product Form Dialog (shared between create and edit)
// ---------------------------------------------------------------------------

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({
    required this.categories,
    this.existing,
  });

  final List<Category> categories;

  /// When non-null this dialog is in edit mode.
  final Product? existing;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _ticketNameCtrl;
  late final TextEditingController _pvpCtrl;
  late final TextEditingController _barcodeCtrl;
  late final FocusNode _nameFocus;
  late final FocusNode _ticketNameFocus;
  late final FocusNode _pvpFocus;
  late final FocusNode _barcodeFocus;
  late IvaType _selectedIvaType;
  String? _selectedCategoryId;
  String? _imagePath;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final prod = widget.existing;
    _nameCtrl = TextEditingController(text: prod?.name.value ?? '');
    _ticketNameCtrl = TextEditingController(
      text: (prod != null && prod.ticketName != prod.name.value)
          ? prod.ticketName
          : '',
    );
    _pvpCtrl = TextEditingController(
      text: prod != null ? prod.pvp.toFixedString() : '',
    );
    _barcodeCtrl = TextEditingController(text: prod?.barcode ?? '');
    _nameFocus = FocusNode();
    _ticketNameFocus = FocusNode();
    _pvpFocus = FocusNode();
    _barcodeFocus = FocusNode();
    _selectedIvaType = prod?.ivaType ?? IvaType.general;
    _selectedCategoryId = prod?.categoryId;
    _imagePath = prod?.imagePath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ticketNameCtrl.dispose();
    _pvpCtrl.dispose();
    _barcodeCtrl.dispose();
    _nameFocus.dispose();
    _ticketNameFocus.dispose();
    _pvpFocus.dispose();
    _barcodeFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<ProductBloc>();
    final pvp = double.tryParse(_pvpCtrl.text.replaceAll(',', '.')) ?? 0;
    final ticketName = _ticketNameCtrl.text.trim();
    final barcode =
        _barcodeCtrl.text.trim().isEmpty ? null : _barcodeCtrl.text.trim();

    if (_isEditing) {
      bloc.add(
        ProductUpdateRequested(
          product: widget.existing!.copyWith(
            name: ProductName.fromTrusted(_nameCtrl.text.trim()),
            ticketName:
                ticketName.isEmpty ? _nameCtrl.text.trim() : ticketName,
            pvp: Money.fromTrusted(pvp),
            ivaType: _selectedIvaType,
            categoryId: _selectedCategoryId,
            imagePath: _imagePath,
            barcode: barcode,
          ),
        ),
      );
    } else {
      bloc.add(
        ProductCreateRequested(
          name: _nameCtrl.text.trim(),
          ticketName: ticketName.isEmpty ? null : ticketName,
          pvp: pvp,
          ivaType: _selectedIvaType,
          categoryId: _selectedCategoryId,
          imagePath: _imagePath,
          barcode: barcode,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing
            ? context.l10n.catalogEditProduct
            : context.l10n.catalogNewProduct,
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image
                Center(
                  child: _ImagePickerAvatar(
                    imagePath: _imagePath,
                    onImagePicked: (path) =>
                        setState(() => _imagePath = path),
                    placeholderIcon: Icons.inventory_2_outlined,
                  ),
                ),
                const SizedBox(height: 16),

                // Name
                MollarTextField(
                  controller: _nameCtrl,
                  focusNode: _nameFocus,
                  autofocus: true,
                  label: context.l10n.catalogFieldProductName,
                  hintText: context.l10n.hintProductName,
                  prefixIcon: Icons.inventory_2_outlined,
                  validator: (String? v) =>
                      validateRequired(
                        v,
                        errorMessage:
                            context.l10n.catalogValidationNameRequired,
                      ) ??
                      validateMaxLength(
                        v,
                        max: 100,
                        errorMessage: context.l10n.validationMaxLength('100'),
                      ),
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  onFieldSubmitted: (_) => _ticketNameFocus.requestFocus(),
                ),
                const SizedBox(height: 12),

                // Ticket name
                MollarTextField(
                  controller: _ticketNameCtrl,
                  focusNode: _ticketNameFocus,
                  label: context.l10n.catalogFieldTicketName,
                  hintText: _nameCtrl.text.trim().isEmpty
                      ? context.l10n.catalogFieldTicketNameHint
                      : context.l10n.catalogFieldTicketNameHintWithName(
                          _nameCtrl.text.trim(),
                        ),
                  prefixIcon: Icons.receipt_outlined,
                  validator: (String? v) => validateMaxLength(
                    v,
                    max: 40,
                    errorMessage: context.l10n.validationMaxLength('40'),
                  ),
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _pvpFocus.requestFocus(),
                ),
                const SizedBox(height: 12),

                // PVP
                MollarTextField(
                  controller: _pvpCtrl,
                  focusNode: _pvpFocus,
                  label: context.l10n.catalogFieldPvp,
                  hintText: context.l10n.hintPvp,
                  prefixIcon: Icons.euro,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [CurrencyInputFormatter()],
                  textInputAction: TextInputAction.next,
                  validator: (String? v) =>
                      validateRequired(
                        v,
                        errorMessage:
                            context.l10n.catalogValidationPriceRequired,
                      ) ??
                      validatePositiveAmount(
                        v,
                        errorMessage:
                            context.l10n.catalogValidationPricePositive,
                      ) ??
                      validateMaxDecimals(
                        v,
                        max: 2,
                        errorMessage:
                            context.l10n.validationMaxDecimals('2'),
                      ),
                  onFieldSubmitted: (_) => _barcodeFocus.requestFocus(),
                ),
                const SizedBox(height: 12),

                // IVA type
                MollarDropdownField<IvaType>(
                  label: context.l10n.catalogFieldIvaType,
                  value: _selectedIvaType,
                  prefixIcon: Icons.percent,
                  items: IvaType.values.map((type) {
                    final label = switch (type) {
                      IvaType.general => context.l10n.catalogIvaGeneral,
                      IvaType.reducido => context.l10n.catalogIvaReducido,
                      IvaType.superreducido =>
                        context.l10n.catalogIvaSuperreducido,
                      IvaType.exento => context.l10n.catalogIvaExento,
                    };
                    return DropdownMenuItem(value: type, child: Text(label));
                  }).toList(),
                  onChanged: (v) =>
                      setState(() => _selectedIvaType = v ?? IvaType.general),
                ),
                const SizedBox(height: 12),

                // Category
                if (widget.categories.isNotEmpty) ...[
                  MollarDropdownField<String?>(
                    label: context.l10n.catalogFieldCategory,
                    value: _selectedCategoryId,
                    prefixIcon: Icons.category_outlined,
                    items: [
                      DropdownMenuItem(
                        child: Text(context.l10n.catalogNoCategory),
                      ),
                      ...widget.categories.map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Row(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: Color(c.color),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(c.name.value),
                            ],
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => _selectedCategoryId = v),
                  ),
                  const SizedBox(height: 12),
                ],

                // Barcode
                MollarTextField(
                  controller: _barcodeCtrl,
                  focusNode: _barcodeFocus,
                  label: context.l10n.catalogFieldBarcode,
                  hintText: context.l10n.hintBarcode,
                  prefixIcon: Icons.barcode_reader,
                  validator: (String? v) => validateMaxLength(
                    v,
                    max: 50,
                    errorMessage: context.l10n.validationMaxLength('50'),
                  ),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            _isEditing ? context.l10n.save : context.l10n.create,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Image Picker Avatar (shared between category and product forms)
// ---------------------------------------------------------------------------

/// Copies the picked file into the app's documents directory and returns
/// the new path. This ensures the image persists even if the original is
/// deleted (e.g. from the camera roll).
Future<String> _saveImageLocally(String sourcePath) async {
  final appDir = await getApplicationDocumentsDirectory();
  final imagesDir = Directory(p.join(appDir.path, 'catalog_images'));
  if (!imagesDir.existsSync()) {
    await imagesDir.create(recursive: true);
  }
  final ext = p.extension(sourcePath);
  final fileName = '${DateTime.now().millisecondsSinceEpoch}$ext';
  final destPath = p.join(imagesDir.path, fileName);
  await File(sourcePath).copy(destPath);
  return destPath;
}

/// Tappable circular avatar that lets the user pick an image from camera or
/// gallery. Shows a placeholder icon when no image is set.
class _ImagePickerAvatar extends StatelessWidget {
  const _ImagePickerAvatar({
    required this.imagePath,
    required this.onImagePicked,
    this.radius = 40,
    this.placeholderIcon = Icons.add_a_photo,
    this.backgroundColor,
  });

  final String? imagePath;
  final ValueChanged<String?> onImagePicked;
  final double radius;
  final IconData placeholderIcon;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = imagePath != null && File(imagePath!).existsSync();

    return GestureDetector(
      onTap: () => _showPickerSheet(context),
      child: CircleAvatar(
        radius: radius,
        backgroundColor:
            backgroundColor ?? theme.colorScheme.surfaceContainerHighest,
        backgroundImage: hasImage ? FileImage(File(imagePath!)) : null,
        child: hasImage
            ? null
            : Icon(
                placeholderIcon,
                size: radius * 0.7,
                color: theme.colorScheme.onSurfaceVariant,
              ),
      ),
    );
  }

  void _showPickerSheet(BuildContext context) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(context.l10n.catalogTakePhoto),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(context.l10n.catalogChooseGallery),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(context, ImageSource.gallery);
                },
              ),
              if (imagePath != null)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    context.l10n.catalogRemoveImage,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onImagePicked(null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (xFile == null) return;
    final savedPath = await _saveImageLocally(xFile.path);
    onImagePicked(savedPath);
  }
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: theme.colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.outline),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 56,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
