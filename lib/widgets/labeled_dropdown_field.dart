import 'package:flutter/material.dart';

import '../constants/color.dart';
import 'custom_dropdown_field.dart';
import 'field_label.dart';

class LabeledDropdownField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final String value;

  final Map<String, IconData> options;
  final ValueChanged<String> onChanged;

  /// Optional "Create new ..." action appended at the bottom of the
  /// dropdown menu (after a divider). Selecting it calls [onCreate]
  /// instead of [onChanged].
  final String? createLabel;
  final VoidCallback? onCreate;

  const LabeledDropdownField({
    super.key,
    required this.label,
    this.isRequired = false,
    required this.value,
    required this.options,
    required this.onChanged,
    this.createLabel,
    this.onCreate,
  });

  static const String _createValue = '__create_new__';

  @override
  Widget build(BuildContext context) {
    final showCreate = onCreate != null && createLabel != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(text: label, isRequired: isRequired),
        const SizedBox(height: 6),
        CustomDropdownField<String>(
          value: value,
          prefixWidget: Icon(
            options[value] ?? options.values.first,
            color: BrandColor.brand1,
            size: 18,
          ),
          items: [
            ...options.keys.map((option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(
                  option,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 14,
                    color: BrandColor.brand1,
                  ),
                ),
              );
            }),
            if (showCreate) ...[
              const DropdownMenuItem<String>(
                enabled: false,
                child: Divider(height: 1),
              ),
              DropdownMenuItem<String>(
                value: _createValue,
                child: Row(
                  children: [
                    const Icon(
                      Icons.add_circle_outline,
                      size: 18,
                      color: BrandColor.brand7,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      createLabel!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: BrandColor.brand7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          onChanged: (selected) {
            if (selected == null) return;
            if (showCreate && selected == _createValue) {
              onCreate!();
              return;
            }
            onChanged(selected);
          },
        ),
      ],
    );
  }
}
