import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

void openPhoto(BuildContext context, String url) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: const CloseButton(),
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(
          child: CachedNetworkImage(
            imageUrl: url,
            errorWidget: (_, _, _) => const Text(
              "Photo didn't load",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    ),
  ),
);
