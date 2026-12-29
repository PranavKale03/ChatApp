/// A geometric avatar: one of the [shapes] in one of the [palettes].
///
/// Stored in the profile's image field as "avatar:3:1", next to photo URLs.
class AvatarDesign {
  const AvatarDesign(this.shape, this.palette);

  /// Everyone has a design before they pick one, the same on every phone.
  factory AvatarDesign.forId(String id) {
    final sum = id.codeUnits.fold(7, (sum, unit) => (sum * 31 + unit) % 9973);
    return AvatarDesign(sum % shapes, sum ~/ shapes % palettes);
  }

  static const shapes = 16;
  static const palettes = 5;
  static final _stored = RegExp(r'^avatar:(\d+):(\d+)$');

  final int shape;
  final int palette;

  /// Null when [value] is a photo URL, empty, or not a design we know.
  static AvatarDesign? tryParse(String value) {
    final match = _stored.firstMatch(value);
    if (match == null) return null;
    final shape = int.parse(match[1]!);
    final palette = int.parse(match[2]!);
    return shape < shapes && palette < palettes
        ? AvatarDesign(shape, palette)
        : null;
  }

  String get stored => 'avatar:$shape:$palette';

  @override
  bool operator ==(Object other) =>
      other is AvatarDesign && other.shape == shape && other.palette == palette;

  @override
  int get hashCode => Object.hash(shape, palette);
}
