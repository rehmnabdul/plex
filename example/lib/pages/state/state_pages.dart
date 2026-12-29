import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_rx/plex_rx.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widget.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class PlexWidgetPage extends StatefulWidget {
  const PlexWidgetPage({super.key});

  @override
  State<PlexWidgetPage> createState() => _PlexWidgetPageState();
}

class _PlexWidgetPageState extends State<PlexWidgetPage> {
  final PlexWidgetController<int> _counter = PlexWidgetController<int>(data: 0);

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexWidget',
      description:
          'Rebuilds from a PlexWidgetController without a full setState tree.',
      group: 'State',
      children: <Widget>[
        DemoSection(
          title: 'Counter',
          child: Column(
            children: <Widget>[
              PlexWidget<int>(
                controller: _counter,
                createWidget: (BuildContext context, dynamic data) {
                  return Text(
                    'Count: $data',
                    style: const TextStyle(fontSize: PlexFontSize.large),
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Increment'),
                buttonClick: () {
                  _counter.setValue((_counter.data ?? 0) + 1);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PlexRxPage extends StatefulWidget {
  const PlexRxPage({super.key});

  @override
  State<PlexRxPage> createState() => _PlexRxPageState();
}

class _PlexRxPageState extends State<PlexRxPage> {
  final PlexRx _name = 'Amina'.plexObs;

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexRx',
      description: 'Observable value with PlexRxWidget rebuilds.',
      group: 'State',
      children: <Widget>[
        DemoSection(
          title: 'Observable text',
          child: Column(
            children: <Widget>[
              Text('Hello ${_name.value}').plexRxWidget(_name),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Rename'),
                buttonClick: () {
                  _name.value = _name.value == 'Amina' ? 'Omar' : 'Amina';
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
