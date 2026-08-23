import 'package:flutter/material.dart';

class AppSidebar extends StatelessWidget {
  final int selectedTimer;
  final ValueChanged<int> onTimerChanged;

  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;

  final String selectedFont;
  final ValueChanged<String> onFontChanged;

  final double selectedMaxWidth;
  final ValueChanged<double> onMaxWidthChanged;

  final VoidCallback onClose;

  const AppSidebar({
    super.key,
    required this.selectedTimer,
    required this.onTimerChanged,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.selectedFont,
    required this.onFontChanged,
    required this.selectedMaxWidth,
    required this.onMaxWidthChanged,
    required this.onClose,
  });

  static const Color sidebarBg = Color(0xFF2C2E31);
  static const Color accentColor = Color(0xFF547A95);
  static const Color textMuted = Color(0xFF646669);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: sidebarBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3C3E42), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(4, 6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'SETTINGS',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: textMuted, size: 20),
                  onPressed: onClose,
                  tooltip: 'Close Settings',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 1. Timer Selection
            _buildSectionTitle('Test Duration'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [15, 30, 60, 120].map((time) {
                final isSelected = selectedTimer == time;
                return ChoiceChip(
                  label: Text('${time}s'),
                  selected: isSelected,
                  selectedColor: accentColor,
                  backgroundColor: Colors.transparent,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : textMuted,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => onTimerChanged(time),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // 2. Max Width Selection
            _buildSectionTitle('Layout Max Width'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _WidthOption(label: '800px', value: 800.0),
                _WidthOption(label: '1000px', value: 1000.0),
                _WidthOption(label: '1200px', value: 1200.0),
                _WidthOption(label: 'Full', value: double.infinity),
              ].map((opt) {
                final isSelected = selectedMaxWidth == opt.value;
                return ChoiceChip(
                  label: Text(opt.label),
                  selected: isSelected,
                  selectedColor: accentColor,
                  backgroundColor: Colors.transparent,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : textMuted,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => onMaxWidthChanged(opt.value),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // 3. Word Category
            _buildSectionTitle('Word Category'),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: selectedCategory,
              isExpanded: true,
              dropdownColor: sidebarBg,
              style: const TextStyle(color: Colors.white),
              items: const [
                DropdownMenuItem(value: 'english_common', child: Text('English Common')),
                DropdownMenuItem(value: 'code_javascript', child: Text('JavaScript Code')),
                DropdownMenuItem(value: 'quotes', child: Text('Quotes')),
              ],
              onChanged: (val) {
                if (val != null) onCategoryChanged(val);
              },
            ),

            const SizedBox(height: 24),

            // 4. Application Font Family
            _buildSectionTitle('App Font Family'),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: selectedFont,
              isExpanded: true,
              dropdownColor: sidebarBg,
              style: const TextStyle(color: Colors.white),
              items: const [
                DropdownMenuItem(value: 'Courier', child: Text('Courier')),
                DropdownMenuItem(value: 'RobotoMono', child: Text('Roboto Mono')),
                DropdownMenuItem(value: 'FiraCode', child: Text('Fira Code')),
              ],
              onChanged: (val) {
                if (val != null) onFontChanged(val);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
    );
  }
}

class _WidthOption {
  final String label;
  final double value;
  _WidthOption({required this.label, required this.value});
}