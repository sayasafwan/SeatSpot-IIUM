// OWNER: Syamil — "− 3 +" group size picker, shared by Book a seat, Check in and the check-out sheet.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PeopleStepper extends StatelessWidget {
  final String label;
  final String? hint;
  final int value;
  final int max;
  final ValueChanged<int>? onChanged; // null = disabled

  const PeopleStepper({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  void _set(int v) {
    HapticFeedback.selectionClick();
    onChanged!(v);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onChanged != null;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (hint != null)
                Text(
                  hint!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          onPressed: enabled && value > 1 ? () => _set(value - 1) : null,
          icon: const Icon(Icons.remove),
          tooltip: 'Fewer people',
        ),
        // Min width so the buttons don't shift between 9 and 10 (grows at big text sizes).
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44),
          child: Semantics(
            label: value == 1 ? '1 person' : '$value people',
            liveRegion: true,
            excludeSemantics: true,
            child: AnimatedSwitcher(
              duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween(begin: 0.7, end: 1.0).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                  ),
                  child: child,
                ),
              ),
              child: Text(
                '$value',
                key: ValueKey(value),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface.withValues(alpha: enabled ? 1 : 0.38),
                ),
              ),
            ),
          ),
        ),
        IconButton.filledTonal(
          onPressed: enabled && value < max ? () => _set(value + 1) : null,
          icon: const Icon(Icons.add),
          tooltip: 'More people',
        ),
      ],
    );
  }
}
