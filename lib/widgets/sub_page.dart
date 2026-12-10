import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';
import 'language_toggle.dart';

/// A page opened on top of a tab, with a back button.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: SubPageBar(title),
    body: ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: child,
          ),
        ),
      ],
    ),
  );
}

class SubPageBar extends StatelessWidget implements PreferredSizeWidget {
  const SubPageBar(this.title, {super.key});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: context.kp.header,
    foregroundColor: Colors.white,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    actions: const [
      Padding(
        padding: EdgeInsets.only(right: 8),
        child: LanguageToggle(color: Colors.white),
      ),
    ],
    title: Text(
      title,
      style: context.text.titleLarge!.copyWith(color: Colors.white),
    ),
  );
}
