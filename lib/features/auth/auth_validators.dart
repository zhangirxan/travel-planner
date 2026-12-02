String? validateEmail(String? v) {
  final email = (v ?? '').trim();
  final at = email.indexOf('@');
  final hasDotAfterAt = at > 0 && email.indexOf('.', at) > at + 1;
  return hasDotAfterAt ? null : 'Email looks wrong';
}

String? validatePassword(String? v) =>
    (v ?? '').length < 8 ? 'At least 8 characters' : null;
