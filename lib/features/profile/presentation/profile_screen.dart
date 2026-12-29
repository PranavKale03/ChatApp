import 'package:kinline/app/session.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/utils/validators.dart';
import 'package:kinline/core/widgets/busy_button.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/core/widgets/photo_source_sheet.dart';
import 'package:kinline/core/widgets/sheet_scaffold.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/profile/presentation/avatar_picker_sheet.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// The signed-in person's own profile.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _about = TextEditingController(text: widget.profile.about);
  late final _profile = context.session.profile.watch();
  bool _isSaving = false;
  bool _isUploading = false;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    (String, Tone) result;
    try {
      await context.session.profile.updateDetails(
        name: _name.text.trim(),
        about: _about.text.trim(),
      );
      result = ('Profile saved.', Tone.success);
    } catch (_) {
      result = ("Your profile wasn't saved. Try again.", Tone.problem);
    }
    if (!mounted) return;
    setState(() => _isSaving = false);
    context.showMessage(result.$1, tone: result.$2);
  }

  Future<void> _changePicture(UserProfile profile) async {
    final choice = await showAvatarPicker(
      context,
      current:
          AvatarDesign.tryParse(profile.imageUrl) ??
          AvatarDesign.forId(profile.id),
    );
    if (choice == null || !mounted) return;
    final repository = context.session.profile;
    final Future<void> Function() save;
    switch (choice) {
      case DesignChoice(:final design):
        save = () => repository.chooseAvatar(design);
      case PhotoChoice():
        final photos = await pickPhotos(context);
        if (photos.isEmpty || !mounted) return;
        save = () => repository.updatePhoto(photos.first);
    }
    setState(() => _isUploading = true);
    try {
      await save();
    } catch (_) {
      if (mounted) {
        context.showMessage(
          "Your picture wasn't updated. Try again.",
          tone: Tone.problem,
        );
      }
    }
    if (mounted) setState(() => _isUploading = false);
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Your profile',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                Space.xl,
                Space.xl,
                Space.xxxl,
              ),
              children: [
                Center(
                  child: StreamBuilder<UserProfile?>(
                    stream: _profile,
                    builder: (context, snapshot) {
                      final profile = snapshot.data ?? widget.profile;
                      return _EditablePhoto(
                        profile: profile,
                        isUploading: _isUploading,
                        onEdit: () => _changePicture(profile),
                      );
                    },
                  ),
                ),
                const SizedBox(height: Space.lg),
                Text(
                  widget.profile.email,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.xxl),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: Validators.required('Enter your name.'),
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: Space.lg),
                TextFormField(
                  controller: _about,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 140,
                  decoration: const InputDecoration(labelText: 'About'),
                ),
                const SizedBox(height: Space.lg),
                BusyButton(
                  label: 'Save changes',
                  isBusy: _isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditablePhoto extends StatelessWidget {
  const _EditablePhoto({
    required this.profile,
    required this.isUploading,
    required this.onEdit,
  });

  final UserProfile profile;
  final bool isUploading;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 128,
      child: Stack(
        children: [
          Center(
            child: PersonAvatar(person: profile, size: 120, travels: true),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: IconButton.filledTonal(
              tooltip: 'Change your avatar',
              style: IconButton.styleFrom(
                minimumSize: const Size.square(48),
                side: BorderSide(color: context.colors.surface, width: 3),
              ),
              onPressed: isUploading ? null : onEdit,
              icon: isUploading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.pencil, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
