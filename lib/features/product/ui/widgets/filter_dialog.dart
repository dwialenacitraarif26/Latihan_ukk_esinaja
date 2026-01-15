import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class FilterDialog extends StatefulWidget {
  final Function(String?) onFilterApplied;
  const FilterDialog({super.key, required this.onFilterApplied});

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  String? selectedCategory;
  final List<String> categories = ["Cup", "Cone", "Bread"];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(20),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Kategori", style: TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.cancel, color: AppColors.primaryPink),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            children: categories.map((cat) {
              bool isSelected = selectedCategory == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: isSelected,
                selectedColor: AppColors.primaryPink.withOpacity(0.3),
                onSelected: (val) => setState(() => selectedCategory = val ? cat : null),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() => selectedCategory = null);
                    widget.onFilterApplied(null);
                    Navigator.pop(context);
                  },
                  child: const Text("Reset"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPink),
                  onPressed: () {
                    widget.onFilterApplied(selectedCategory);
                    Navigator.pop(context);
                  },
                  child: const Text("Filter", style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}