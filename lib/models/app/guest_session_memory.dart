final Map<String, String> _values = <String, String>{};

/// Returns the value a guest stored under [key], or null.
String? readGuestSession(String key) => _values[key];

/// Keeps [value] under [key] until the app closes.
void writeGuestSession(String key, String value) => _values[key] = value;
