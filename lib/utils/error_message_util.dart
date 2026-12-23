// Converts an exception into a short user-facing message by stripping the
// common "Bad state: " / "Exception: " prefixes Dart throws at callers.
String errorMessageText(Object error) {
  var text = error.toString();
  if (text.startsWith('Bad state: ')) {
    text = text.substring('Bad state: '.length);
  } else if (text.startsWith('Exception: ')) {
    text = text.substring('Exception: '.length);
  }
  return text;
}
