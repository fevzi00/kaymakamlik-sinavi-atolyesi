import 'package:flutter/material.dart';

/// One shared, text-first answer surface. Feedback is never color-only.
class AnswerOption extends StatelessWidget {
  final String label;
  final String marker;
  final bool selected;
  final bool? correct;
  final VoidCallback? onTap;
  const AnswerOption({
    super.key,
    required this.label,
    required this.marker,
    this.selected = false,
    this.correct,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final emphasized = selected || correct == true;
    final foreground = correct == false
        ? c.onErrorContainer
        : emphasized
        ? c.onPrimaryContainer
        : c.onSurface;
    final status = correct == true
        ? 'Doğru cevap'
        : correct == false
        ? 'Seçtiğin cevap · tekrar incele'
        : null;
    return Semantics(
      selected: selected,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: correct == false
              ? c.errorContainer
              : emphasized
              ? c.primaryContainer
              : c.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: emphasized ? foreground : c.outlineVariant),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      marker,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                        if (status != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            status,
                            style: TextStyle(
                              color: foreground,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (emphasized) ...[
                    const SizedBox(width: 8),
                    Icon(
                      correct == false
                          ? Icons.close_rounded
                          : Icons.check_rounded,
                      size: 20,
                      color: foreground,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
