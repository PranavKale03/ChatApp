import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A pushed screen: the band on top, the page on a sheet with rounded corners.
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({super.key, this.title, required this.body});

  final String? title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.chatColors.band,
      appBar: AppBar(title: title == null ? null : Text(title!)),
      body: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Corner.card),
        ),
        child: ColoredBox(
          color: context.colors.surface,
          child: SizedBox.expand(child: body),
        ),
      ),
    );
  }
}
