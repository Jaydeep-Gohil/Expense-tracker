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

  const LabeledDropdownField({
    super.key,
    required this.label,
    this.isRequired = false,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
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
          items: options.keys.map((option) {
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
          }).toList(),
          onChanged: (selected) {
            if (selected != null) {
              onChanged(selected);
            }
          },
        ),
      ],
    );
  }
}
