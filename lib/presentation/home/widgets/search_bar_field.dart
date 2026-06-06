import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Search input for the Home screen. Stateless on purpose — the query lives in
/// [ProductProvider]; this widget only reports changes upward.
class SearchBarField extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final String value;

  const SearchBarField({
    super.key,
    required this.onChanged,
    this.value = '',
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search products, brands...',
        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
        suffixIcon: value.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close, size: 20),
                color: AppColors.textSecondary,
                onPressed: () => onChanged(''),
              )
            : null,
      ),
    );
  }
}
