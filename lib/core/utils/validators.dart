abstract final class Validators {
  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter an email address.';
    // Deliberately loose. Firebase is the real judge of an address.
    return RegExp(r'^\S+@\S+\.\S+$').hasMatch(text)
        ? null
        : 'Check the email address. It should look like name@example.com.';
  }

  static String? newPassword(String? value) =>
      (value?.length ?? 0) < 8 ? 'Use at least 8 characters.' : null;

  static String? Function(String?) required(String message) =>
      (value) => (value?.trim().isEmpty ?? true) ? message : null;
}
