import 'dart:async';
import 'dart:io';

import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/photo_source_sheet.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_controller.dart';
import 'package:kinline/features/chat/presentation/widgets/emoji_panel.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Writes, edits and sends messages.
class Composer extends StatefulWidget {
  const Composer({super.key, required this.controller});

  final ConversationController controller;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  Message? _editing;
  String _draft = '';
  bool _showsEmoji = false;

  ConversationController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncEditing);
    _focus.addListener(() {
      if (_focus.hasFocus && _showsEmoji) setState(() => _showsEmoji = false);
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_syncEditing);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Swaps the draft for the message being edited, and back afterwards.
  void _syncEditing() {
    final next = _controller.editing;
    if (next?.id == _editing?.id) return;
    if (_editing == null) _draft = _text.text;
    _editing = next;
    _text.text = next?.body ?? _draft;
    if (next != null) _focus.requestFocus();
  }

  Future<void> _submit() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final isEdit = _editing != null;
    final sending = _controller.submit(text);
    if (!isEdit) _text.clear();
    try {
      await sending;
      if (mounted) unawaited(context.session.offerPush());
    } catch (_) {
      if (!mounted) return;
      if (_text.text.isEmpty) _text.text = text;
      context.showMessage(
        isEdit
            ? "Your edit wasn't saved. Try again."
            : "That didn't send. Your message is back in the box.",
      );
    }
  }

  Future<void> _addPhotos() async {
    final photos = await pickPhotos(context, allowMultiple: true);
    if (photos.isNotEmpty) await _sendPhotos(photos);
  }

  Future<void> _sendPhotos(List<File> photos) async {
    final failed = await _controller.sendImages(photos);
    if (failed.isEmpty || !mounted) return;
    context.showMessage(
      failed.length == 1
          ? "A photo didn't send."
          : "${failed.length} photos didn't send.",
      action: SnackBarAction(
        label: 'Try again',
        onPressed: () => _sendPhotos(failed),
      ),
    );
  }

  void _toggleEmoji() {
    if (_showsEmoji) {
      _focus.requestFocus();
    } else {
      _focus.unfocus();
      setState(() => _showsEmoji = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_showsEmoji,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _showsEmoji = false);
      },
      child: Material(
        color: context.colors.surface,
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => _StatusStrip(
                      isEditing: _controller.editing != null,
                      uploadsLeft: _controller.uploadsLeft,
                      onCancelEdit: _controller.stopEditing,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(Space.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: 'Add photos',
                          onPressed: _addPhotos,
                          icon: const Icon(LucideIcons.imagePlus),
                        ),
                        Expanded(child: _buildField(context)),
                        const SizedBox(width: Space.sm),
                        _SendButton(
                          text: _text,
                          controller: _controller,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                  if (_showsEmoji) EmojiPanel(controller: _text),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: _text,
      focusNode: _focus,
      minLines: 1,
      maxLines: 5,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.multiline,
      decoration: InputDecoration(
        hintText: 'Message',
        fillColor: context.colors.surfaceContainer,
        contentPadding: const EdgeInsets.fromLTRB(18, 12, 0, 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        suffixIcon: IconButton(
          tooltip: _showsEmoji ? 'Show keyboard' : 'Show emoji',
          onPressed: _toggleEmoji,
          icon: Icon(_showsEmoji ? LucideIcons.keyboard : LucideIcons.smile),
        ),
      ),
    );
  }
}

/// Fades up as soon as there is something to send.
class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.text,
    required this.controller,
    required this.onPressed,
  });

  final TextEditingController text;
  final ConversationController controller;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([text, controller]),
      builder: (context, _) {
        final canSend = text.text.trim().isNotEmpty;
        final isEditing = controller.editing != null;
        return AnimatedScale(
          scale: canSend ? 1 : 0.88,
          duration: Motion.of(context, Motion.quick),
          curve: Motion.curve,
          child: IconButton.filled(
            tooltip: isEditing ? 'Save changes' : 'Send',
            style: IconButton.styleFrom(minimumSize: const Size.square(48)),
            onPressed: canSend ? onPressed : null,
            icon: Icon(isEditing ? LucideIcons.check : LucideIcons.arrowUp),
          ),
        );
      },
    );
  }
}

/// Sits above the field while editing or uploading, and folds away after.
class _StatusStrip extends StatelessWidget {
  const _StatusStrip({
    required this.isEditing,
    required this.uploadsLeft,
    required this.onCancelEdit,
  });

  final bool isEditing;
  final int uploadsLeft;
  final VoidCallback onCancelEdit;

  @override
  Widget build(BuildContext context) {
    final label = isEditing
        ? 'Editing message'
        : uploadsLeft > 0
        ? 'Sending ${uploadsLeft == 1 ? 'photo' : '$uploadsLeft photos'}…'
        : null;
    return AnimatedSize(
      duration: Motion.of(context, Motion.quick),
      curve: Motion.curve,
      child: label == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(left: Space.lg, right: Space.sm),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: context.text.titleSmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    if (isEditing)
                      TextButton(
                        onPressed: onCancelEdit,
                        child: const Text('Cancel'),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.all(Space.md),
                        child: SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
