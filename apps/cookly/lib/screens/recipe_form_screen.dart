import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/recipe_repository.dart';
import '../utils/layout.dart';
import '../utils/validators.dart';
import '../widgets/category_icon.dart';
import '../widgets/recipe_photo.dart';
import '../widgets/recipe_widgets.dart';

/// Add or edit a recipe (Feature 1). The template follows the order:
/// title → ingredients → cooking instructions → pictures, then details.
///
/// Only the title is required. Keyboard-friendly: "Next" moves between
/// fields, the focused field scrolls above the on-screen keyboard, and
/// dragging the list or tapping empty space closes the keyboard.
class RecipeFormScreen extends StatefulWidget {
  const RecipeFormScreen({super.key, required this.uid, this.existing});

  final String uid;
  final Recipe? existing;

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

/// A text field's controller plus its focus node.
class _Line {
  _Line([String text = ''])
    : controller = TextEditingController(text: text),
      focus = FocusNode();

  final TextEditingController controller;
  final FocusNode focus;

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  /// Photos are stored inside the recipe document, which Firestore caps at
  /// 1 MiB, so keep their combined base64 size comfortably under that.
  static const _maxPhotoChars = 880000;

  /// Extra room kept between a focused field and the keyboard, so the
  /// field and the "Add" button under it stay visible while typing.
  static const _scrollPadding = EdgeInsets.fromLTRB(20, 20, 20, 120);

  final _formKey = GlobalKey<FormState>();
  final _titleKey = GlobalKey();
  final _title = TextEditingController();
  final _titleFocus = FocusNode();

  /// Invisible, non-text focus target. Closing the keyboard moves focus
  /// here instead of just "unfocusing", so the browser/OS can't hand focus
  /// back to the last text field (which re-opened the keyboard and jumped
  /// the page to that field, e.g. after the photo picker closed).
  final _restingFocus = FocusNode(
    debugLabel: 'formResting',
    skipTraversal: true,
  );
  final _servings = TextEditingController();
  late final List<_Line> _ingredients;
  late final List<_Line> _steps;
  late List<String> _photos;
  RecipeCategory? _category;
  Difficulty? _difficulty;
  late int _rating;
  late bool _favorite;
  late final String _initialSnapshot;
  bool _saving = false;
  bool _pickingPhotos = false;
  bool _triedToSave = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    _title.text = r?.title ?? '';
    _servings.text = r?.servings?.toString() ?? '';
    _ingredients = [
      for (final i
          in (r?.ingredients.isNotEmpty == true ? r!.ingredients : ['']))
        _Line(i),
    ];
    _steps = [
      for (final s
          in (r?.instructions.isNotEmpty == true ? r!.instructions : ['']))
        _Line(s),
    ];
    _photos = [...?r?.photos];
    _category = r?.category;
    _difficulty = r?.difficulty;
    _rating = r?.rating ?? 0;
    _favorite = r?.favorite ?? false;
    _initialSnapshot = _snapshot();
  }

  @override
  void dispose() {
    _title.dispose();
    _titleFocus.dispose();
    _restingFocus.dispose();
    _servings.dispose();
    for (final l in [..._ingredients, ..._steps]) {
      l.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------- data

  List<String> _texts(List<_Line> lines) => lines
      .map((l) => l.controller.text.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  Recipe _buildRecipe() => Recipe(
    id: widget.existing?.id ?? '',
    title: _title.text.trim(),
    ingredients: _texts(_ingredients),
    instructions: _texts(_steps),
    photos: _photos,
    category: _category,
    difficulty: _difficulty,
    rating: _rating,
    favorite: _favorite,
    servings: num.tryParse(_servings.text.trim())?.round(),
  );

  String _snapshot() => jsonEncode(_buildRecipe().toMap());
  bool get _hasChanges => _snapshot() != _initialSnapshot;

  // ------------------------------------------------------------ feedback

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Speaks a message to screen-reader users.
  void _announce(String message) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  /// Closes the on-screen keyboard without letting focus snap back later.
  void _dismissKeyboard() => _restingFocus.requestFocus();

  // ------------------------------------------------------ list editing

  void _addLine(List<_Line> lines) {
    if (lines.length >= 100) return;
    final line = _Line();
    setState(() => lines.add(line));
    // Keep the keyboard up and jump straight into the new field.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) line.focus.requestFocus();
    });
  }

  void _removeLine(List<_Line> lines, int index) {
    final removed = lines.removeAt(index);
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  /// "Next" on an ingredient: go to the next one, or add a new row when
  /// typing in the last one, or move on to the steps when it's empty.
  void _onIngredientSubmitted(int index) {
    final isLast = index == _ingredients.length - 1;
    if (!isLast) {
      _ingredients[index + 1].focus.requestFocus();
    } else if (_ingredients[index].controller.text.trim().isNotEmpty) {
      _addLine(_ingredients);
    } else {
      _steps.first.focus.requestFocus();
    }
  }

  // ------------------------------------------------------------- photos

  Future<void> _addPhotos() async {
    _dismissKeyboard();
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

  // --------------------------------------------------------------- save

  Future<void> _save() async {
    // Close the keyboard so the result message isn't hidden behind it.
    _dismissKeyboard();
    setState(() => _triedToSave = true);

    if (!_formKey.currentState!.validate()) {
      const message = 'Add a title to save your recipe.';
      _announce(message);
      _snack(message);
      final titleContext = _titleKey.currentContext;
      if (titleContext != null) {
        await Scrollable.ensureVisible(
          titleContext,
          duration: const Duration(milliseconds: 250),
          alignment: 0.1,
        );
      }
      _titleFocus.requestFocus();
      return;
    }

    setState(() => _saving = true);
    final recipe = _buildRecipe();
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

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your changes to this recipe won\'t be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  // -------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final optional = Text(
      'Optional',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );

    return PopScope(
      canPop: _saving || !_hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmDiscard()) navigator.pop();
      },
      child: Scaffold(
        // Shrinks the page when the keyboard opens so nothing hides behind it.
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Text(_isEdit ? 'Edit recipe' : 'New recipe'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(
                key: const Key('saveRecipeButton'),
                style: FilledButton.styleFrom(minimumSize: const Size(72, 44)),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Saving',
                        ),
                      )
                    : const Text('Save'),
              ),
            ),
          ],
        ),
        body: GestureDetector(
          // Tapping empty space closes the keyboard.
          behavior: HitTestBehavior.translucent,
          onTap: _dismissKeyboard,
          child: Focus(
            focusNode: _restingFocus,
            child: Form(
              key: _formKey,
              autovalidateMode: _triedToSave
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final writing = <Widget>[
                    // 1. Title (the only required field)
                    _Section(
                      key: _titleKey,
                      step: 1,
                      title: 'Title',
                      trailing: Text(
                        'Required',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: TextFormField(
                        key: const Key('recipeTitleField'),
                        controller: _title,
                        focusNode: _titleFocus,
                        maxLength: 120,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        scrollPadding: _scrollPadding,
                        onFieldSubmitted: (_) =>
                            _ingredients.first.focus.requestFocus(),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Recipe title',
                          hintText: 'e.g. Matcha banana pancakes',
                          counterText: '',
                        ),
                        validator: Validators.recipeTitle,
                      ),
                    ),
                    // 2. Ingredients
                    _Section(
                      step: 2,
                      title: 'Ingredients',
                      trailing: optional,
                      child: _EditableList(
                        lines: _ingredients,
                        itemLabel: 'Ingredient',
                        hint: 'e.g. 2 cups flour',
                        addLabel: 'Add ingredient',
                        fieldKeyPrefix: 'ingredient',
                        scrollPadding: _scrollPadding,
                        onAdd: () => _addLine(_ingredients),
                        onRemove: (i) => _removeLine(_ingredients, i),
                        onSubmitted: _onIngredientSubmitted,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                    // 3. Instructions
                    _Section(
                      step: 3,
                      title: 'Cooking instructions',
                      trailing: optional,
                      child: _EditableList(
                        lines: _steps,
                        itemLabel: 'Step',
                        hint: 'Describe this step',
                        addLabel: 'Add step',
                        numbered: true,
                        multiline: true,
                        fieldKeyPrefix: 'step',
                        scrollPadding: _scrollPadding,
                        onAdd: () => _addLine(_steps),
                        onRemove: (i) => _removeLine(_steps, i),
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  ];
                  final extras = <Widget>[
                    // 4. Pictures
                    _Section(
                      step: 4,
                      title: 'Pictures',
                      trailing: Text(
                        'Optional · ${_photos.length}/${Recipe.maxPhotos}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (var i = 0; i < _photos.length; i++)
                            _PhotoThumb(
                              photo: _photos[i],
                              category: _category,
                              index: i,
                              onRemove: () =>
                                  setState(() => _photos.removeAt(i)),
                            ),
                          if (_photos.length < Recipe.maxPhotos)
                            _AddPhotoTile(
                              busy: _pickingPhotos,
                              count: _photos.length,
                              onTap: _pickingPhotos ? null : _addPhotos,
                            ),
                        ],
                      ),
                    ),
                    // 5. Details
                    _Section(
                      step: 5,
                      title: 'Details',
                      trailing: optional,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Category'),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final c in RecipeCategory.values)
                                ChoiceChip(
                                  avatar: Icon(c.icon, size: 18),
                                  label: Text(c.label),
                                  selected: _category == c,
                                  tooltip: _category == c
                                      ? 'Tap again to clear'
                                      : null,
                                  // Tap the selected chip again to clear it.
                                  onSelected: (sel) => setState(
                                    () => _category = sel ? c : null,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          const _FieldLabel('Difficulty'),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<Difficulty>(
                              showSelectedIcon: false,
                              emptySelectionAllowed: true,
                              segments: [
                                for (final d in Difficulty.values)
                                  ButtonSegment(value: d, label: Text(d.label)),
                              ],
                              selected: {?_difficulty},
                              onSelectionChanged: (s) => setState(
                                () => _difficulty = s.isEmpty ? null : s.first,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              const _FieldLabel('Rating'),
                              const Spacer(),
                              if (_rating > 0)
                                TextButton(
                                  onPressed: () => setState(() => _rating = 0),
                                  child: const Text('Clear rating'),
                                ),
                            ],
                          ),
                          StarRating(
                            rating: _rating,
                            size: 30,
                            onChanged: (v) => setState(() => _rating = v),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: 180,
                            child: TextFormField(
                              controller: _servings,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              scrollPadding: _scrollPadding,
                              onChanged: (_) => setState(() {}),
                              onFieldSubmitted: (_) => _dismissKeyboard(),
                              decoration: const InputDecoration(
                                labelText: 'Servings',
                              ),
                              validator: Validators.optionalNumber,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Favorite'),
                            subtitle: const Text(
                              'Show it with the Favorites filter',
                            ),
                            value: _favorite,
                            onChanged: (v) => setState(() => _favorite = v),
                          ),
                        ],
                      ),
                    ),
                  ];
                  final saveButton = FilledButton.icon(
                    key: const Key('saveRecipeBottomButton'),
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check),
                    label: Text(_isEdit ? 'Save changes' : 'Save recipe'),
                  );

                  // Wide screens: write on the left, pictures and details on
                  // the right, so the form uses the full width.
                  if (constraints.maxWidth >= Breakpoints.expanded) {
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 6,
                                child: Column(children: writing),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 5,
                                child: Column(children: extras),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(width: 280, child: saveButton),
                        ],
                      ),
                    );
                  }
                  return ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                    children: [
                      ...writing,
                      ...extras,
                      const SizedBox(height: 8),
                      saveButton,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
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
                  ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        '$step',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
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
    required this.lines,
    required this.itemLabel,
    required this.hint,
    required this.addLabel,
    required this.fieldKeyPrefix,
    required this.scrollPadding,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    this.onSubmitted,
    this.numbered = false,
    this.multiline = false,
  });

  final List<_Line> lines;
  final String itemLabel;
  final String hint;
  final String addLabel;
  final String fieldKeyPrefix;
  final EdgeInsets scrollPadding;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onChanged;
  final ValueChanged<int>? onSubmitted;
  final bool numbered;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (var i = 0; i < lines.length; i++)
          Padding(
            key: ObjectKey(lines[i]),
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: SizedBox(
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
                ),
                Expanded(
                  child: TextFormField(
                    key: Key('$fieldKeyPrefix$i'),
                    controller: lines[i].controller,
                    focusNode: lines[i].focus,
                    minLines: 1,
                    maxLines: multiline ? 5 : 1,
                    scrollPadding: scrollPadding,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: multiline
                        ? TextInputType.multiline
                        : TextInputType.text,
                    textInputAction: multiline
                        ? TextInputAction.newline
                        : TextInputAction.next,
                    onFieldSubmitted: onSubmitted == null
                        ? null
                        : (_) => onSubmitted!(i),
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      // Read aloud by screen readers ("Ingredient 2").
                      labelText: '$itemLabel ${i + 1}',
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      hintText: hint,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ${itemLabel.toLowerCase()} ${i + 1}',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: lines.length == 1 ? null : () => onRemove(i),
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: lines.length >= 100 ? null : onAdd,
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
    required this.index,
    required this.onRemove,
  });

  final String photo;
  final RecipeCategory? category;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            image: true,
            label: 'Photo ${index + 1}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: RecipePhoto(photo: photo, category: category),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: 'Remove photo ${index + 1}',
              onPressed: onRemove,
              icon: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({
    required this.onTap,
    required this.busy,
    required this.count,
  });

  final VoidCallback? onTap;
  final bool busy;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Add photos, $count of ${Recipe.maxPhotos} added',
      excludeSemantics: true,
      child: SizedBox.square(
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
      ),
    );
  }
}
