import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';
import 'brand_logo.dart';
import 'common.dart';
import 'toran.dart';

/// A view across the river, shared by the entrance and both role dashboards.
class GhatHeader extends StatelessWidget {
  const GhatHeader({
    super.key,
    this.entrance = false,
    this.actions,
    this.subtitle,
  });

  final bool entrance;
  final Widget? actions;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final title = entrance
        ? context.text.headlineMedium
        : context.text.titleLarge;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: context.kp.header,
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, bounds) => Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: bounds.maxHeight * 3,
                    foregroundDecoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.kp.header,
                          context.kp.header.withValues(alpha: 0),
                        ],
                        stops: const [0, .42],
                      ),
                    ),
                    child: Image.asset(
                      'assets/brand/haridwar_dusk.webp',
                      height: bounds.maxHeight,
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      context.kp.header,
                      context.kp.header.withValues(alpha: .91),
                      context.kp.header.withValues(
                        alpha: actions == null ? .08 : .64,
                      ),
                    ],
                    stops: const [0, .38, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: entrance ? 14 : 6,
                        ),
                        child: Row(
                          spacing: 8,
                          children: [
                            BrandLogo(size: entrance ? 48 : 34),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      context.l.appTitle,
                                      maxLines: 1,
                                      style: title!.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    subtitle ?? context.l.appSubtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.bodySmall!.copyWith(
                                      color: const Color(0xFFFFE7B5),
                                      shadows: const [
                                        Shadow(
                                          color: Colors.black87,
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ?actions,
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Toran(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
