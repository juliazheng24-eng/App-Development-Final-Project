import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/recipe_repository.dart';
import '../utils/validators.dart';
import '../widgets/recipe_photo.dart';
import '../widgets/category_icon.dart';
import '../widgets/recipe_widgets.dart';

/// Add or edit a recipe (Feature 1). The template follows the order:
/// title → ingredients → cooking instructions → pictures, then details.
class RecipeFormScreen extends StatefulWidget {
  const RecipeFormScreen({super.key, required this.uid, this.existing});

  final String uid;
  final Recipe? existing;

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  /// Photos are stored inside the recipe document, which Firestore caps at
  /// 1 MiB, so keep their combined base64 size comfortably under that.
  static const _maxPhotoChars = 880000;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final List<TextEditingController> _ingredients;
  late final List<TextEditingController> _steps;
  late final TextEditingController _servings;
  late final TextEditingController _calories;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _fat;
  late List<String> _photos;
  late RecipeCategory _category;
  late Difficulty _difficulty;
  late int _rating;
  late bool _favorite;
  bool _saving = false;
  bool _pickingPhotos = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    String num(Object? v) => v == null ? '' : '$v';
    _title = TextEditingController(text: r?.title ?? '');
    _ingredients = [
      for (final i
          in (r?.ingredients.isNotEmpty == true ? r!.ingredients : ['']))
        TextEditingController(text: i),
    ];
    _steps = [
      for (final s
          in (r?.instructions.isNotEmpty == true ? r!.instructions : ['']))
        TextEditingController(text: s),
    ];
    _servings = TextEditingController(text: num(r?.servings));
    _calories = TextEditingController(text: num(r?.nutrition.calories));
    _protein = TextEditingController(text: num(r?.nutrition.protein));
    _carbs = TextEditingController(text: num(r?.nutrition.carbs));
    _fat = TextEditingController(text: num(r?.nutrition.fat));
    _photos = [...?r?.photos];
    _category = r?.category ?? RecipeCategory.dinner;
    _difficulty = r?.difficulty ?? Difficulty.easy;
    _rating = r?.rating ?? 0;
    _favorite = r?.favorite ?? false;
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _servings,
      _calories,
      _protein,
      _carbs,
      _fat,
      ..._ingredients,
      ..._steps,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _addPhotos() async {
    final remaining = Recipe.maxPhotos - _photos.length;
    if (remaining <= 0) {
      _snack('You can add up to ${Recipe.maxPhotos} photos.');
      return;
    }
    setState(() => _pickingPhotos = true);
    try {
      final picked = await ImagePicker().pickMultiImage(
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 65,
      );
      var added = 0;
      var tooBig = false;
      for (final file in picked.take(remaining)) {
        final encoded = base64Encode(await file.readAsBytes());
        final total = _photos.fold<int>(0, (sum, p) => sum + p.length);
        if (total + encoded.length > _maxPhotoChars) {
          tooBig = true;
          break;
        }
        _photos.add(encoded);
        added++;
      }
      if (picked.length > remaining) {
        _snack('Only $remaining more photo${remaining == 1 ? '' : 's'} fit.');
      } else if (tooBig) {
        _snack('That photo is too large to add. Try a smaller one.');
      } else if (added > 0) {
        _snack('Added $added photo${added == 1 ? '' : 's'}.');
      }
    } catch (e) {
      _snack('Could not add photos: $e');
    } finally {
      if (mounted) setState(() => _pickingPhotos = false);
    }
  }

  List<String> _texts(List<TextEditingController> list) =>
      list.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();

  int? _int(TextEditingController c) => num.tryParse(c.text.trim())?.round();
  double? _double(TextEditingController c) =>
      num.tryParse(c.text.trim())?.toDouble();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      _snack('Please fix the highlighted fields.');
      return;
    }
    setState(() => _saving = true);
    final recipe = Recipe(
      id: widget.existing?.id ?? '',
      title: _title.text.trim(),
      ingredients: _texts(_ingredients),
      instructions: _texts(_steps),
      photos: _photos,
      category: _category,
      difficulty: _difficulty,
      rating: _rating,
      favorite: _favorite,
      servings: _int(_servings),
      nutrition: Nutrition(
        calories: _int(_calories),
        protein: _double(_protein),
        carbs: _double(_carbs),
        fat: _double(_fat),
      ),
    );
    final repo = context.read<RecipeRepository>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (_isEdit) {
        await repo.updateRecipe(widget.uid, recipe);
      } else {
        await repo.addRecipe(widget.uid, recipe);
      }
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Recipe updated' : 'Recipe saved')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit recipe' : 'New recipe'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              key: const Key('saveRecipeButton'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
              children: [
                // 1. Title
                _Section(
                  step: 1,
                  title: 'Title',
                  child: TextFormField(
                    key: const Key('recipeTitleField'),
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Matcha banana pancakes',
                    ),
                    validator: Validators.recipeTitle,
                  ),
                ),
                // 2. Ingredients
                _Section(
                  step: 2,
                  title: 'Ingredients',
                  child: _EditableList(
                    controllers: _ingredients,
                    hint: 'e.g. 2 cups flour',
                    addLabel: 'Add ingredient',
                    fieldKeyPrefix: 'ingredient',
                    onChanged: () => setState(() {}),
                  ),
                ),
                // 3. Instructions
                _Section(
                  step: 3,
                  title: 'Cooking instructions',
                  child: _EditableList(
                    controllers: _steps,
                    hint: 'Describe this step',
                    addLabel: 'Add step',
                    numbered: true,
                    multiline: true,
                    fieldKeyPrefix: 'step',
                    onChanged: () => setState(() {}),
                  ),
                ),
                // 4. Pictures
                _Section(
                  step: 4,
                  title: 'Pictures',
                  trailing: Text(
                    '${_photos.length}/${Recipe.maxPhotos}',
                    style: theme.textTheme.bodySmall,
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (var i = 0; i < _photos.length; i++)
                        _PhotoThumb(
                          photo: _photos[i],
                          category: _category,
                          onRemove: () => setState(() => _photos.removeAt(i)),
                        ),
                      if (_photos.length < Recipe.maxPhotos)
                        _AddPhotoTile(
                          busy: _pickingPhotos,
                          onTap: _pickingPhotos ? null : _addPhotos,
                        ),
                    ],
                  ),
                ),
                // 5. Details
                _Section(
                  step: 5,
                  title: 'Details',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Category', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in RecipeCategory.values)
                            ChoiceChip(
                              avatar: Icon(c.icon, size: 18),
                              label: Text(c.label),
                              selected: _category == c,
                              onSelected: (_) => setState(() => _category = c),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text('Difficulty', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<Difficulty>(
                          showSelectedIcon: false,
                          segments: [
                            for (final d in Difficulty.values)
                              ButtonSegment(value: d, label: Text(d.label)),
                          ],
                          selected: {_difficulty},
                          onSelectionChanged: (s) =>
                              setState(() => _difficulty = s.first),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('Rating', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 4),
                      StarRating(
                        rating: _rating,
                        size: 30,
                        onChanged: (v) => setState(() => _rating = v),
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Favorite'),
                        subtitle: const Text(
                          'Favorites show first in your list',
                        ),
                        value: _favorite,
                        onChanged: (v) => setState(() => _favorite = v),
                      ),
                    ],
                  ),
                ),
                // 6. Nutrition
                _Section(
                  step: 6,
                  title: 'Servings & nutrition',
                  trailing: Text('optional', style: theme.textTheme.bodySmall),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _numberField(_servings, 'Servings')),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField(_calories, 'Calories')),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _numberField(_protein, 'Protein (g)'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField(_carbs, 'Carbs (g)')),
                          const SizedBox(width: 10),
                          Expanded(child: _numberField(_fat, 'Fat (g)')),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _numberField(TextEditingController c, String label) => TextFormField(
    controller: c,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label),
    validator: Validators.optionalNumber,
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.step,
    required this.title,
    required this.child,
    this.trailing,
  });

  final int step;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      '$step',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// A growable list of text fields (ingredients or steps).
class _EditableList extends StatelessWidget {
  const _EditableList({
    required this.controllers,
    required this.hint,
    required this.addLabel,
    required this.onChanged,
    required this.fieldKeyPrefix,
    this.numbered = false,
    this.multiline = false,
  });

  final List<TextEditingController> controllers;
  final String hint;
  final String addLabel;
  final VoidCallback onChanged;
  final String fieldKeyPrefix;
  final bool numbered;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (var i = 0; i < controllers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: numbered
                        ? Text(
                            '${i + 1}.',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : Icon(
                            Icons.circle,
                            size: 7,
                            color: theme.colorScheme.primary,
                          ),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    key: Key('$fieldKeyPrefix$i'),
                    controller: controllers[i],
                    minLines: 1,
                    maxLines: multiline ? 5 : 1,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: multiline
                        ? TextInputAction.newline
                        : TextInputAction.next,
                    decoration: InputDecoration(hintText: hint),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: controllers.length == 1
                      ? null
                      : () {
                          controllers.removeAt(i).dispose();
                          onChanged();
                        },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: controllers.length >= 100
                ? null
                : () {
                    controllers.add(TextEditingController());
                    onChanged();
                  },
            icon: const Icon(Icons.add),
            label: Text(addLabel),
          ),
        ),
      ],
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({
    required this.photo,
    required this.category,
    required this.onRemove,
  });

  final String photo;
  final RecipeCategory category;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: RecipePhoto(photo: photo, category: category),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.onTap, required this.busy});

  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 96,
      child: Material(
        color: scheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Center(
            child: busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_a_photo_outlined, color: scheme.primary),
                      const SizedBox(height: 4),
                      Text(
                        'Add photo',
                        style: TextStyle(fontSize: 12, color: scheme.primary),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
