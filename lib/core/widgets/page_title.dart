import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The large title at the top of a tab.
class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.leading});

  final String text;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, 0),
        child: Row(
          children: [
            if (leading != null) ...[
              ExcludeSemantics(child: leading),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: Text(text, style: context.text.headlineMedium),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
