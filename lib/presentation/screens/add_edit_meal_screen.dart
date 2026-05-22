import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/models.dart';
import '../../providers/repository_provider.dart';

class AddEditMealScreen extends ConsumerStatefulWidget {
  final Meal? meal;
  final VoidCallback onSaved;

  const AddEditMealScreen({super.key, this.meal, required this.onSaved});

  @override
  ConsumerState<AddEditMealScreen> createState() => _AddEditMealScreenState();
}

class _AddEditMealScreenState extends ConsumerState<AddEditMealScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _areaController;
  late final TextEditingController _instructionsController;
  late final TextEditingController _thumbnailController;
  bool _isLoading = false;

  late final FocusNode _nameFocusNode;
  late final FocusNode _categoryFocusNode;
  late final FocusNode _areaFocusNode;
  late final FocusNode _thumbnailFocusNode;
  late final FocusNode _instructionsFocusNode;

  bool get _isEditing => widget.meal != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.meal?.name ?? '');
    _categoryController =
        TextEditingController(text: widget.meal?.category ?? '');
    _areaController = TextEditingController(text: widget.meal?.area ?? '');
    _instructionsController =
        TextEditingController(text: widget.meal?.instructions ?? '');
    _thumbnailController =
        TextEditingController(text: widget.meal?.thumbnail ?? '');

    _nameFocusNode = FocusNode();
    _categoryFocusNode = FocusNode();
    _areaFocusNode = FocusNode();
    _thumbnailFocusNode = FocusNode();
    _instructionsFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _areaController.dispose();
    _instructionsController.dispose();
    _thumbnailController.dispose();

    _nameFocusNode.dispose();
    _categoryFocusNode.dispose();
    _areaFocusNode.dispose();
    _thumbnailFocusNode.dispose();
    _instructionsFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(mealRepositoryProvider);
      final data = {
        'meal': _nameController.text.trim(),
        'category': _categoryController.text.trim(),
        'area': _areaController.text.trim(),
        'instructions': _instructionsController.text.trim(),
        'meal_thumb': _thumbnailController.text.trim(),
      };

      if (_isEditing) {
        await repository.updateMeal(widget.meal!.id, data);
      } else {
        await repository.createMeal(data);
      }

      widget.onSaved();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Meal updated!' : 'Meal created!'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Meal' : 'Add New Meal'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Form header hint
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _isEditing
                            ? 'Update the fields below and save your changes.'
                            : 'Fill in the details to add a new meal to your collection.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.primary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              _buildField(
                context,
                controller: _nameController,
                focusNode: _nameFocusNode,
                nextFocusNode: _categoryFocusNode,
                label: 'Meal Name',
                hint: 'Enter meal name',
                icon: Icons.restaurant_rounded,
                required: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a meal name';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              _buildField(
                context,
                controller: _categoryController,
                focusNode: _categoryFocusNode,
                nextFocusNode: _areaFocusNode,
                label: 'Category',
                hint: 'e.g., Beef, Chicken, Seafood',
                icon: Icons.category_rounded,
                required: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a category';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              _buildField(
                context,
                controller: _areaController,
                focusNode: _areaFocusNode,
                nextFocusNode: _thumbnailFocusNode,
                label: 'Area / Cuisine',
                hint: 'e.g., Italian, Japanese, American',
                icon: Icons.location_on_rounded,
                required: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the cuisine area';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              _buildField(
                context,
                controller: _thumbnailController,
                focusNode: _thumbnailFocusNode,
                nextFocusNode: _instructionsFocusNode,
                label: 'Thumbnail URL',
                hint: 'https://example.com/image.jpg',
                icon: Icons.image_rounded,
                keyboardType: TextInputType.url,
                validator: (value) {
                  if (value != null && value.trim().isNotEmpty) {
                    final uri = Uri.tryParse(value.trim());
                    if (uri == null || !uri.hasScheme) {
                      return 'Please enter a valid URL';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // Instructions (multi-line)
              TextFormField(
                controller: _instructionsController,
                focusNode: _instructionsFocusNode,
                decoration: InputDecoration(
                  labelText: 'Instructions *',
                  hintText: 'How to prepare this meal...',
                  prefixIcon: const Icon(Icons.menu_book_rounded),
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                maxLines: 6,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                inputFormatters: [TrimTextInputFormatter()],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter cooking instructions';
                  }
                  if (value.trim().length < 10) {
                    return 'Instructions must be at least 10 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              // Submit button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isEditing
                                  ? Icons.save_rounded
                                  : Icons.add_circle_outline_rounded,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              _isEditing ? 'Update Meal' : 'Create Meal',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Cancel button
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    BuildContext context, {
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocusNode,
    required String label,
    required String hint,
    required IconData icon,
    bool required = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction:
          nextFocusNode != null ? TextInputAction.next : TextInputAction.done,
      inputFormatters: [TrimTextInputFormatter()],
      onFieldSubmitted: (_) {
        if (nextFocusNode != null) {
          FocusScope.of(context).requestFocus(nextFocusNode);
        }
      },
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
    );
  }
}

class TrimTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final trimmed = newValue.text.trimLeft();
    final offsetDiff = newValue.text.length - trimmed.length;
    final newOffset =
        (newValue.selection.baseOffset - offsetDiff).clamp(0, trimmed.length);

    return TextEditingValue(
      text: trimmed,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }
}
