import 'package:flutter/material.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSearchTap;
  final VoidCallback? onTap;
  final bool readOnly;

  const SearchBarWidget({
    super.key,
    this.controller,
    this.hintText = 'Search for Vehicle Type, Services Type.....',
    this.onChanged,
    this.onSearchTap,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 40.0,
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: cs.outline, width: 1.0),
        ),
        child: Row(
          children: [
            const SizedBox(width: 10.0),
            Icon(Icons.search, color: cs.onSurfaceVariant, size: 18.0),
            const SizedBox(width: 8.0),
            Expanded(
              child: TextField(
                controller: controller,
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface,
                ),
                onChanged: onChanged,
                readOnly: readOnly,
                onTap: onTap,
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: TextStyle(
                    fontSize: 12.5,
                    color: cs.onSurfaceVariant,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                  filled: false,
                ),
              ),
            ),
            InkWell(
              onTap: onSearchTap ?? onTap,
              child: Container(
                width: 40.0,
                height: 40.0,
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(9.0),
                    bottomRight: Radius.circular(9.0),
                  ),
                ),
                child: Icon(Icons.search, color: cs.onPrimary, size: 18.0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
