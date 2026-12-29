import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/busy_button.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/block_person.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Reports [person], with [message] attached when it is about one.
Future<void> reportPerson(
  BuildContext context,
  UserProfile person, {
  Message? message,
}) async {
  final alsoBlock = await showSheet<bool>(
    context,
    builder: (_) => _ReportSheet(person: person, message: message),
  );
  if (alsoBlock == null || !context.mounted) return;
  if (alsoBlock) {
    await applyBlock(
      context,
      person,
      message: 'Report sent. ${person.name} is blocked.',
    );
  } else {
    context.showMessage('Report sent. Thank you.', tone: Tone.success);
  }
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.person, this.message});

  final UserProfile person;
  final Message? message;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _details = TextEditingController();
  ReportReason? _reason;
  bool _alsoBlock = true;
  bool _isBusy = false;
  String? _problem;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reason;
    if (reason == null) {
      setState(() => _problem = 'Choose what is wrong first.');
      return;
    }
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    try {
      await context.session.contacts.report(
        widget.person.id,
        reason: reason,
        details: _details.text.trim(),
        message: widget.message,
      );
      if (mounted) Navigator.of(context).pop(_alsoBlock);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _problem = "Your report wasn't sent. Check your connection and retry.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const inset = EdgeInsets.symmetric(horizontal: Space.xl);
    return SheetFrame(
      leading: IconDot(LucideIcons.flag, context.chatColors.coral),
      title: 'Report ${widget.person.name}',
      subtitle: widget.message == null
          ? "They won't be told."
          : "This message goes with your report. They won't be told.",
      padding: const EdgeInsets.only(top: Space.md, bottom: Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RadioGroup<ReportReason>(
            groupValue: _reason,
            onChanged: (reason) => setState(() {
              _reason = reason;
              _problem = null;
            }),
            child: Column(
              children: [
                for (final reason in ReportReason.values)
                  RadioListTile(
                    value: reason,
                    title: Text(reason.label),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Space.md,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.xl,
              Space.sm,
              Space.xl,
              Space.sm,
            ),
            child: TextField(
              controller: _details,
              minLines: 1,
              maxLines: 4,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Anything to add? (optional)',
                counterText: '',
              ),
            ),
          ),
          SwitchListTile(
            value: _alsoBlock,
            onChanged: (value) => setState(() => _alsoBlock = value),
            title: const Text('Block them too'),
            contentPadding: inset,
          ),
          if (_problem case final problem?)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                Space.sm,
                Space.xl,
                0,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  problem,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, 0),
            child: BusyButton(
              label: 'Send report',
              isBusy: _isBusy,
              onPressed: _send,
            ),
          ),
        ],
      ),
    );
  }
}
