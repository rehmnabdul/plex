import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';

/// Callback invoked when a [PlexRx] value changes.
typedef PlexRxListener = void Function();

/// Observable value that notifies [PlexRxListener] callbacks.
class PlexRx {
  String id = UniqueKey().toString();
  Object _value;
  final List<PlexRxListener> _listeners = List.empty(growable: true);

  Object get value {
    return _value;
  }

  set value(Object value) {
    _value = value;
    for (var element in _listeners) {
      element.call();
    }
  }

  PlexRx(this._value);
}

/// Wraps any object in a [PlexRx] observable.
extension PlexRxExt on Object {
  PlexRx get plexObs => PlexRx(this);
}

/// Widget that rebuilds when a [PlexRx] value changes.
class PlexRxWidget extends StatefulWidget {
  final Widget _widget;
  final PlexRx _rx;

  const PlexRxWidget(this._widget, this._rx, {super.key});

  @override
  State<PlexRxWidget> createState() => _PlexRxWidgetState();
}

class _PlexRxWidgetState extends State<PlexRxWidget> {
  late PlexRxListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = () => setState(() {});
    widget._rx._listeners.add(_listener);
  }

  @override
  void dispose() {
    super.dispose();
    widget._rx._listeners.remove(_listener);
  }

  @override
  Widget build(BuildContext context) {
    return widget._widget;
  }
}

extension PlexRxWidgetExt on Widget {
  PlexRxWidget plexRxWidget(PlexRx rx) => PlexRxWidget(this, rx);
}
