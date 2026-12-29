import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/glass.dart';
import 'package:kinline/core/widgets/photo_source_sheet.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_controller.dart';
import 'package:kinline/features/chat/presentation/widgets/emoji_panel.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Writes, edits and sends messages.
class Composer extends StatefulWidget {
  const Composer({super.key, required this.controller, required this.onSent});

  final ConversationController controller;

  /// Called once the server has a new message.
  final VoidCallback onSent;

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
      if (mounted && !isEdit) widget.onSent();
    } catch (_) {
      if (!mounted) return;
      if (_text.text.isEmpty) _text.text = text;
      context.showMessage(
        isEdit
            ? "Your edit wasn't saved. Try again."
            : "That didn't send. Your message is back in the box.",
        tone: Tone.problem,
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
      tone: Tone.problem,
      action: (label: 'Try again', onPressed: () => _sendPhotos(failed)),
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
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.md, 10, Space.md, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Glass(
                          radius: _controlSize / 2,
                          opacity: _glassOpacity,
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
                              _buildField(context),
                            ],
                          ),
                        ),
                      ),
                      _SendButton(
                        text: _text,
                        controller: _controller,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: Motion.of(context, Motion.standard),
                    curve: Motion.curve,
                    alignment: Alignment.topCenter,
                    // Leaves the panel's shadow whole.
                    clipBehavior: Clip.none,
                    child: _showsEmoji
                        ? Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Glass(
                              radius: Corner.card,
                              opacity: _glassOpacity,
                              child: EmojiPanel(controller: _text),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _FieldButton(
          tooltip: 'Add photos',
          icon: LucideIcons.imagePlus,
          onPressed: _addPhotos,
        ),
        Expanded(
          child: TextField(
            controller: _text,
            focusNode: _focus,
            minLines: 1,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: 'Message',
              hintStyle: context.text.bodyLarge?.copyWith(
                color: _quietInk(context),
              ),
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        _FieldButton(
          tooltip: _showsEmoji ? 'Show keyboard' : 'Show emoji',
          icon: _showsEmoji ? LucideIcons.keyboard : LucideIcons.smile,
          onPressed: _toggleEmoji,
        ),
      ],
    );
  }
}

const _controlSize = 52.0;

/// Messages pass behind it, and what is being written must stay readable.
const _glassOpacity = 0.65;

/// The usual grey is too faint once a bubble's colour shows through.
Color _quietInk(BuildContext context) =>
    context.colors.onSurface.withValues(alpha: 0.75);

Widget _popIn(Widget child, Animation<double> animation) => ScaleTransition(
  scale: animation,
  child: FadeTransition(opacity: animation, child: child),
);

/// A button inside the message field.
class _FieldButton extends StatelessWidget {
  const _FieldButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    color: _quietInk(context),
    constraints: const BoxConstraints.tightFor(
      width: 48,
      height: _controlSize - 2,
    ),
    icon: AnimatedSwitcher(
      duration: Motion.of(context, Motion.standard),
      transitionBuilder: _popIn,
      child: Icon(icon, key: ValueKey(icon), size: 22),
    ),
  );
}

/// Pops in beside the field as soon as there is something to send.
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
        final icon = isEditing ? LucideIcons.check : LucideIcons.send;
        final duration = Motion.of(context, Motion.standard);
        return ExcludeSemantics(
          excluding: !canSend,
          child: AnimatedContainer(
            duration: duration,
            curve: Motion.curve,
            width: canSend ? _controlSize + Space.sm : 0,
            height: _controlSize,
            child: OverflowBox(
              minWidth: _controlSize,
              maxWidth: _controlSize,
              alignment: Alignment.centerRight,
              child: AnimatedScale(
                scale: canSend ? 1 : 0,
                duration: duration,
                curve: Motion.curve,
                child: IconButton.filled(
                  tooltip: isEditing ? 'Save changes' : 'Send',
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(_controlSize),
                    elevation: 3,
                    shadowColor: Colors.black38,
                    // It shrinks away when empty, so it never looks disabled.
                    disabledBackgroundColor: context.colors.primary,
                    disabledForegroundColor: context.colors.onPrimary,
                  ),
                  onPressed: canSend
                      ? () {
                          HapticFeedback.lightImpact();
                          onPressed();
                        }
                      : null,
                  icon: AnimatedSwitcher(
                    duration: duration,
                    transitionBuilder: _popIn,
                    child: Padding(
                      key: ValueKey(icon),
                      // The plane's weight sits up and right; this centres it.
                      padding: isEditing
                          ? EdgeInsets.zero
                          : const EdgeInsets.only(top: 2, right: 2),
                      child: Icon(icon, size: 22),
                    ),
                  ),
                ),
              ),
            ),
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
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: context.text.titleSmall?.copyWith(
                          color: context.colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    if (isEditing)
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: context.colors.onPrimaryContainer,
                        ),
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
