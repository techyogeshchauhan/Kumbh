import 'package:flutter/material.dart';

import '../app/theme.dart';

/// A numbered step that turns into a green tick when it is done.
class StepTile extends StatelessWidget {
  const StepTile({
    super.key,
    required this.number,
    required this.done,
    required this.title,
    this.child,
  });

  final int number;
  final bool done;
  final String title;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.kp;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Semantics(
          checked: done,
          child: CircleAvatar(
            radius: 16,
            backgroundColor: done ? KpColors.light.ok : c.soft,
            child: done
                ? const Icon(Icons.check, size: 20, color: Colors.white)
                : Text(
                    '$number',
                    style: context.text.titleSmall!.copyWith(
                      color: c.saffronInk,
                    ),
                  ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(title, style: context.text.titleMedium),
              ),
              ?child,
            ],
          ),
        ),
      ],
    );
  }
}
