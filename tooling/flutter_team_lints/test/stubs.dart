/// Minimal stand-ins for Flutter, bloc and shared_preferences types.
/// The rules match classes by name, so tests don't need the real packages.
const stubs = r'''
class Color { const Color(int v); const Color.fromARGB(int a, int r, int g, int b); }
class MaterialColor extends Color { const MaterialColor(int v) : super(v); }
class Colors {
  static const MaterialColor red = MaterialColor(0);
  static const Color transparent = MaterialColor(1);
}
class Text { const Text(String data, {Object? style}); }
class TextSpan { const TextSpan({String? text}); }
class InputDecoration { const InputDecoration({String? hintText, String? labelText}); }
extension Tr on String { String tr() => this; }

class ChangeNotifier { void dispose() {} }
class TextEditingController extends ChangeNotifier {}
class FocusNode extends ChangeNotifier {}
abstract class StreamSubscription<T> { Future<void> cancel(); }
abstract class Timer { void cancel(); }
abstract class StatefulWidget {}
abstract class State<T extends StatefulWidget> { void dispose() {} void initState() {} }

abstract class BlocBase<S> {
  BlocBase(S s);
  bool get isClosed => false;
  void emit(S s) {}
  Future<void> close() async {}
}
abstract class Cubit<S> extends BlocBase<S> { Cubit(super.s); }

abstract class SharedPreferences {
  Future<bool> setString(String key, String value);
  Future<bool> setBool(String key, bool value);
}
''';
