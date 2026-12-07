import 'dart:io';

/// Where the adventofcode.com session cookie is saved between runs.
///
/// Delete this file when the token expires to be asked for a new one.
const sessionTokenPath = '.dart_tool/aoc/.session_token';

/// Returns the saved adventofcode.com session token, asking for one in the
/// terminal and saving it to [sessionTokenPath] the first time.
String getSessionToken() {
  final sessionToken = _readSessionToken();
  if (sessionToken != null) {
    return sessionToken;
  }

  final token = _promptSessionToken();
  _writeSessionToken(token);
  return token;
}

String? _readSessionToken() {
  try {
    final token = _clean(File(sessionTokenPath).readAsStringSync());
    if (token.isNotEmpty) {
      return token;
    }
  } catch (e) {
    print('Error reading session token: $e');
  }
  return null;
}

void _writeSessionToken(String token) {
  try {
    File(sessionTokenPath)
        .create(recursive: true)
        .then((file) => file.writeAsStringSync(token));
  } catch (e) {
    print('Error writing session token: $e');
  }
}

String _promptSessionToken() {
  stdout.write(_kSessionTokenPromptMessage);
  final token = _clean(stdin.readLineSync() ?? '');
  stdout.writeln();
  if (token.isEmpty) {
    print('Session token cannot be empty!');
    return _promptSessionToken();
  }
  return token;
}

/// The bare cookie value from a saved or pasted token.
///
/// Removes whitespace and line endings, which a cookie can't contain and
/// which editors and `echo` add to the end of a file, plus surrounding
/// quotes and a `session=` prefix copied along with the value.
String _clean(String token) {
  var value = token.trim();
  if (value.startsWith('session=')) value = value.substring(8);
  if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
    value = value.substring(1, value.length - 1);
  }
  return value.trim();
}

const String _kSessionTokenPromptMessage = '''
  ╔════════════════════════════════════════════════════════════════════════════╗
  ║                          Session token required!                           ║
  ║                                                                            ║
  ║  Please visit https://adventofcode.com and log in.                         ║
  ║                                                                            ║
  ║  Once logged in, get your session token from the cookie:                   ║
  ║  1. Open DevTools (F12)                                                    ║
  ║  2. Go to Application > Cookies > https://adventofcode.com                 ║
  ║  3. Copy the value of the `session` cookie                                 ║
  ║                                                                            ║
  ╚════════════════════════════════════════════════════════════════════════════╝

  Please enter your session token: 
  ''';
