import 'package:kinline/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The shape of the chat list while it loads.
class ChatListSkeleton extends StatelessWidget {
  const ChatListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );

    return Semantics(
      label: 'Loading your chats',
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        itemBuilder: (_, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              bar(52, 52),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(110 + (index % 3) * 24, 14),
                  const SizedBox(height: 10),
                  bar(170 + (index % 4) * 18, 12),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
