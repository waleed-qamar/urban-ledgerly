// lib/core/widgets/searchable_dropdown.dart
import 'package:flutter/material.dart';

class SearchableDropdown<T extends Object> extends StatefulWidget {
  const SearchableDropdown({
    super.key,
    required this.items,
    required this.displayStringForOption,
    required this.onSelected,
    this.initialText,
    this.enabled = true,
    this.labelText = 'Select',
    this.errorText,
    this.filter,
    this.prefixIcon,
  });

  final List<T> items;
  final String Function(T) displayStringForOption;
  final ValueChanged<T> onSelected;
  final String? initialText;
  final bool enabled;
  final String labelText;
  final String? errorText;
  final Widget? prefixIcon;

  /// Optional custom filter. Defaults to case-insensitive substring match
  /// on displayStringForOption.
  final bool Function(T item, String query)? filter;

  @override
  State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T extends Object>
    extends State<SearchableDropdown<T>> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  String? _selectedText;
  bool _showAllOptions = false;

  @override
  void initState() {
    super.initState();
    _selectedText = widget.initialText;
    _controller = TextEditingController(text: widget.initialText ?? '');
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant SearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialText != oldWidget.initialText &&
        widget.initialText != _selectedText) {
      _selectedText = widget.initialText;
      if (!_focusNode.hasFocus) {
        _controller.text = widget.initialText ?? '';
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) {
      _showAllOptions = true;
      // Select existing text so typing immediately replaces it while still
      // showing the full dropdown list on click.
      if (_controller.text.isNotEmpty) {
        _controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _controller.text.length,
        );
      }
    } else {
      _showAllOptions = false;
    }
  }

  void _openAllOptions() {
    if (!widget.enabled) return;
    _showAllOptions = true;
    if (!_focusNode.hasFocus) {
      _focusNode.requestFocus();
    } else {
      // Force RawAutocomplete to re-evaluate optionsBuilder while focused.
      final current = _controller.value;
      _controller.value = current.copyWith(
        selection: TextSelection(
          baseOffset: 0,
          extentOffset: current.text.length,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dropdownWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320.0;

        return RawAutocomplete<T>(
          textEditingController: _controller,
          focusNode: _focusNode,
          displayStringForOption: widget.displayStringForOption,
          optionsBuilder: (textEditingValue) {
            final query = textEditingValue.text.trim().toLowerCase();
            final matchesSelected =
                _selectedText != null &&
                textEditingValue.text.trim().toLowerCase() ==
                    _selectedText!.trim().toLowerCase();

            if (_showAllOptions || query.isEmpty || matchesSelected) {
              return widget.items;
            }
            return widget.items.where((item) {
              if (widget.filter != null) return widget.filter!(item, query);
              return widget
                  .displayStringForOption(item)
                  .toLowerCase()
                  .contains(query);
            });
          },
          onSelected: (item) {
            if (!widget.enabled) return;
            _selectedText = widget.displayStringForOption(item);
            _showAllOptions = false;
            widget.onSelected(item);
            _focusNode.unfocus();
          },
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: widget.enabled,
              onTap: _openAllOptions,
              onChanged: (value) {
                if (_showAllOptions) {
                  _showAllOptions = false;
                }
              },
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: widget.labelText,
                errorText: widget.errorText,
                prefixIcon: widget.prefixIcon,
                suffixIcon: IconButton(
                  tooltip: 'Show options',
                  onPressed: widget.enabled ? _openAllOptions : null,
                  icon: const Icon(Icons.arrow_drop_down, size: 22),
                ),
              ),
              onSubmitted: (_) => onFieldSubmitted(),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: 240,
                    maxWidth: dropdownWidth,
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final item = options.elementAt(index);
                      final label = widget.displayStringForOption(item);
                      final isCurrentlySelected =
                          _selectedText != null &&
                          label.trim().toLowerCase() ==
                              _selectedText!.trim().toLowerCase();

                      return InkWell(
                        onTap: () => onSelected(item),
                        child: Container(
                          color: isCurrentlySelected
                              ? Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.08)
                              : null,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: isCurrentlySelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (isCurrentlySelected)
                                Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
