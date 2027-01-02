/// Values kept for a guest only while the app stays open.
///
/// On the web they live in the browser tab, so they survive a page reload in
/// the middle of a game and vanish with the tab. Elsewhere they are held in
/// memory until the app closes.
library;

export 'package:cards/models/app/guest_session_memory.dart'
    if (dart.library.js_interop) 'package:cards/models/app/guest_session_web.dart';
