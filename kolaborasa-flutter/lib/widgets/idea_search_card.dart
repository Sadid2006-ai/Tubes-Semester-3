import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/category_model.dart';

/// Kartu pencarian putih melayang dengan tata letak vertikal di HP
/// dan horizontal di tablet.
class IdeaSearchCard extends StatelessWidget {
  const IdeaSearchCard({
    super.key,
    required this.locationController,
    required this.categories,
    required this.selectedCategoryId,
    required this.totalIdeas,
    required this.onCategoryChanged,
    required this.onSearch,
    this.showWelcomeHeader = false,
  });

  final TextEditingController locationController;
  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final int totalIdeas;
  final ValueChanged<int?> onCategoryChanged;
  final VoidCallback onSearch;
  final bool showWelcomeHeader;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showWelcomeHeader) ...[
            RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                children: const [
                  TextSpan(text: 'Selamat Datang di '),
                  TextSpan(
                    text: 'Kolaborasa',
                    style: TextStyle(color: AppTheme.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Bagikan ide mu untuk memajukan kota mu',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 640;
              if (isTablet) {
                return Row(
                  children: [
                    Expanded(flex: 3, child: _buildLocationField()),
                    const SizedBox(width: 10),
                    Expanded(flex: 3, child: _buildCategoryField()),
                    const SizedBox(width: 10),
                    Expanded(flex: 2, child: _buildTotalIdeasField()),
                    const SizedBox(width: 10),
                    _buildSearchButton(compact: true),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildLocationField(),
                  const SizedBox(height: 10),
                  _buildCategoryField(),
                  const SizedBox(height: 10),
                  _buildTotalIdeasField(),
                  const SizedBox(height: 12),
                  _buildSearchButton(compact: false),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLocationField() {
    return TextField(
      controller: locationController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSearch(),
      decoration: InputDecoration(
        labelText: 'Location',
        hintText: 'Cari lokasi...',
        prefixIcon: const Icon(
          Icons.location_on_outlined,
          color: AppTheme.primary,
          size: 20,
        ),
        suffixIcon: locationController.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  locationController.clear();
                  onSearch();
                },
                icon: const Icon(Icons.close, size: 18),
                tooltip: 'Hapus lokasi',
              )
            : null,
        isDense: true,
      ),
    );
  }

  Widget _buildCategoryField() {
    final validSelected = categories.any((c) => c.id == selectedCategoryId)
        ? selectedCategoryId
        : null;

    return DropdownButtonFormField<int?>(
      key: ValueKey(validSelected),
      initialValue: validSelected,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Kategori',
        prefixIcon: Icon(
          Icons.description_outlined,
          color: AppTheme.primary,
          size: 20,
        ),
        isDense: true,
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Semua Kategori', overflow: TextOverflow.ellipsis),
        ),
        ...categories.map(
          (cat) => DropdownMenuItem<int?>(
            value: cat.id,
            child: Text(cat.name, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: onCategoryChanged,
    );
  }

  Widget _buildTotalIdeasField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            color: AppTheme.primary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Total Ide',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  '$totalIdeas Ide',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchButton({required bool compact}) {
    if (compact) {
      return SizedBox(
        height: 48,
        width: 48,
        child: ElevatedButton(
          onPressed: onSearch,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accent,
            foregroundColor: AppTheme.textPrimary,
            padding: EdgeInsets.zero,
            shape: const CircleBorder(),
          ),
          child: const Icon(Icons.search_rounded, size: 22),
        ),
      );
    }

    return SizedBox(
      height: 46,
      child: ElevatedButton.icon(
        onPressed: onSearch,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accent,
          foregroundColor: AppTheme.textPrimary,
          shape: const StadiumBorder(),
        ),
        icon: const Icon(Icons.search_rounded, size: 20),
        label: const Text('Cari Ide'),
      ),
    );
  }
}
