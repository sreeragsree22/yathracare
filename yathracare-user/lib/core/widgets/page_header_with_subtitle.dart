import 'package:flutter/material.dart';

class PageHeaderWithSubtitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBackPressed;
  final bool centerTitle;
  final Widget? trailing;

  const PageHeaderWithSubtitle({
    super.key,
    required this.title,
    this.subtitle,
    this.onBackPressed,
    this.centerTitle = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: onBackPressed ?? () => Navigator.pop(context),
        ),
        if (!centerTitle) const SizedBox(width: 8.0),
        Expanded(
          child: Column(
            crossAxisAlignment: centerTitle
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
                textAlign: centerTitle ? TextAlign.center : TextAlign.start,
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2.0),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 11.0,
                    color: cs.onSurfaceVariant,
                  ),
                  textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                ),
              ],
            ],
          ),
        ),
        if (trailing != null)
          trailing!
        else if (centerTitle)
          const SizedBox(width: 48.0),
      ],
    );
  }
}
