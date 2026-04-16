import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Public: FormField variant – use inside a Form (register / edit profile)
// [items]        : list of raw values (e.g. English job/country names)
// [labelBuilder] : optional – converts a raw value to a display label
//                  (e.g. English → Greek country name)
// ---------------------------------------------------------------------------

class SearchablePickerFormField extends FormField<String?> {
  SearchablePickerFormField({
    super.key,
    required List<String> items,
    super.initialValue,
    ValueChanged<String?>? onChanged,
    super.validator,
    required InputDecoration decoration,
    String Function(String)? labelBuilder,
    bool includeOther = false,
    String otherValue = '__other__',
    String otherLabel = 'Other…',
    String searchHint = 'Search…',
  }) : super(
         autovalidateMode: AutovalidateMode.disabled,
         builder: (FormFieldState<String?> field) {
           final label = labelBuilder ?? (s) => s;
           final isOther = field.value == otherValue;
           final displayText = isOther
               ? otherLabel
               : (field.value == null ? '' : label(field.value!));

           return InkWell(
             borderRadius: BorderRadius.circular(14),
             onTap: () async {
               final raw = await showModalBottomSheet<String?>(
                 context: field.context,
                 isScrollControlled: true,
                 shape: const RoundedRectangleBorder(
                   borderRadius: BorderRadius.vertical(
                     top: Radius.circular(20),
                   ),
                 ),
                 builder: (_) => _PickerSheet(
                   items: items,
                   labelBuilder: label,
                   currentValue: field.value,
                   includeOther: includeOther,
                   otherValue: otherValue,
                   otherLabel: otherLabel,
                   includeNull: false,
                   nullLabel: '',
                   searchHint: searchHint,
                 ),
               );
               if (raw == null) return; // dismissed
               final selected = raw.isEmpty ? null : raw;
               field.didChange(selected);
               onChanged?.call(selected);
             },
             child: InputDecorator(
               decoration: decoration.copyWith(errorText: field.errorText),
               isEmpty: displayText.isEmpty,
               child: Row(
                 children: [
                   Expanded(
                     child: Text(
                       displayText,
                       overflow: TextOverflow.ellipsis,
                       maxLines: 1,
                       style: const TextStyle(
                         fontSize: 15.5,
                         fontWeight: FontWeight.w600,
                         color: Colors.black87,
                         height: 1.15,
                       ),
                     ),
                   ),
                   const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
                 ],
               ),
             ),
           );
         },
       );
}

// Keep old name as alias for backward compat with existing call sites
typedef JobSearchFormField = SearchablePickerFormField;

// ---------------------------------------------------------------------------
// Public: standalone function – use outside a Form (home screen filters)
// Returns: null = dismissed | '' = "All/None" selected | string = picked value
// ---------------------------------------------------------------------------

Future<String?> showJobPickerSheet(
  BuildContext context, {
  required List<String> items,
  String Function(String)? labelBuilder,
  String? currentValue,
  bool includeNull = false,
  String nullLabel = 'All',
  String searchHint = 'Search…',
}) {
  return showModalBottomSheet<String?>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _PickerSheet(
      items: items,
      labelBuilder: labelBuilder ?? (s) => s,
      currentValue: currentValue,
      includeOther: false,
      otherValue: '__other__',
      otherLabel: '',
      includeNull: includeNull,
      nullLabel: nullLabel,
      searchHint: searchHint,
    ),
  );
}

// ---------------------------------------------------------------------------
// Private: the actual bottom-sheet widget
// ---------------------------------------------------------------------------

class _PickerSheet extends StatefulWidget {
  final List<String> items;
  final String Function(String) labelBuilder;
  final String? currentValue;
  final bool includeOther;
  final String otherValue;
  final String otherLabel;
  final bool includeNull;
  final String nullLabel;
  final String searchHint;

  const _PickerSheet({
    required this.items,
    required this.labelBuilder,
    required this.currentValue,
    required this.includeOther,
    required this.otherValue,
    required this.otherLabel,
    required this.includeNull,
    required this.nullLabel,
    required this.searchHint,
  });

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  final _ctrl = TextEditingController();
  late List<String> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    _ctrl.addListener(_filter);
  }

  void _filter() {
    final q = _ctrl.text.trim().toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.items
          : widget.items
                .where((v) => widget.labelBuilder(v).toLowerCase().contains(q))
                .toList();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool _isSelected(String? v) => widget.currentValue == v;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (ctx, scrollCtrl) {
        return Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Search field
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: ListenableBuilder(
                    listenable: _ctrl,
                    builder: (_, _) => _ctrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _ctrl.clear,
                          )
                        : const SizedBox.shrink(),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  isDense: true,
                ),
              ),
            ),
            const Divider(height: 1),
            // List
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                children: [
                  if (widget.includeNull)
                    ListTile(
                      title: Text(
                        widget.nullLabel,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      selected: _isSelected(null),
                      selectedTileColor: Colors.blue.withOpacity(0.08),
                      trailing: _isSelected(null)
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                      onTap: () => Navigator.pop(context, ''),
                    ),
                  if (_filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No results',
                          style: TextStyle(color: Colors.black45),
                        ),
                      ),
                    )
                  else
                    for (final value in _filtered)
                      ListTile(
                        title: Text(widget.labelBuilder(value)),
                        selected: _isSelected(value),
                        selectedTileColor: Colors.blue.withOpacity(0.08),
                        trailing: _isSelected(value)
                            ? const Icon(Icons.check, color: Colors.blue)
                            : null,
                        onTap: () => Navigator.pop(context, value),
                      ),
                  if (widget.includeOther) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: Text(widget.otherLabel),
                      selected: _isSelected(widget.otherValue),
                      selectedTileColor: Colors.blue.withOpacity(0.08),
                      trailing: _isSelected(widget.otherValue)
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                      onTap: () => Navigator.pop(context, widget.otherValue),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
