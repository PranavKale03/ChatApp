import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/validators.dart';
import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/busy_button.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:kinline/features/chat/presentation/conversation_screen.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for an email, then opens the chat with whoever has it.
Future<void> startNewChat(BuildContext context) async {
  final person = await showSheet<UserProfile>(
    context,
    builder: (_) => const _NewChatSheet(),
  );
  if (person != null && context.mounted) openConversation(context, person);
}

class _NewChatSheet extends StatefulWidget {
  const _NewChatSheet();

  @override
  State<_NewChatSheet> createState() => _NewChatSheetState();
}

class _NewChatSheetState extends State<_NewChatSheet> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _isBusy = false;
  String? _problem;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    String problem;
    try {
      final person = await context.session.contacts.addByEmail(_email.text);
      if (mounted) Navigator.of(context).pop(person);
      return;
    } on AddContactFailure catch (failure) {
      problem = switch (failure) {
        AddContactFailure.isSelf => "That's your own email.",
        AddContactFailure.blocked =>
          'You blocked this person. Unblock them in Settings first.',
        AddContactFailure.notFound =>
          'No Kinline account uses that email. Check it, or ask them to join.',
      };
    } catch (_) {
      problem = "Couldn't add them. Check your connection and try again.";
    }
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SheetFrame(
      leading: IconDot(LucideIcons.messageSquarePlus, context.chatColors.sun),
      title: 'New chat',
      subtitle: 'Enter the email they use on Kinline.',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _email,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              validator: Validators.email,
              forceErrorText: _problem,
              onChanged: (_) {
                if (_problem != null) setState(() => _problem = null);
              },
              onFieldSubmitted: (_) => _add(),
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: Space.lg),
            BusyButton(label: 'Start chat', isBusy: _isBusy, onPressed: _add),
          ],
        ),
      ),
    );
  }
}
