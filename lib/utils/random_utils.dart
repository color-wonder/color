import 'dart:math';

/// Generates a random URL-safe string (used for PKCE verifiers and OAuth
/// state). Shared by the Gemini / OpenAI auth services so the charset and
/// length handling stay in one place.
String generateRandomString(int length) {
  const String charset =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
  final Random random = Random.secure();
  return List.generate(length, (_) => charset[random.nextInt(charset.length)])
      .join();
}
