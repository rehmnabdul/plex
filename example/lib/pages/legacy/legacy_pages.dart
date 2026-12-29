// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_widget.dart';
import 'package:plex/plex_widgets/plex_adv_data_table.dart';
import 'package:plex/plex_widgets/plex_input_widget.dart';
import 'package:plex_app/data/gallery_sample_data.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class AdvanceDataTablePage extends StatefulWidget {
  const AdvanceDataTablePage({super.key});

  @override
  State<AdvanceDataTablePage> createState() => _AdvanceDataTablePageState();
}

class _AdvanceDataTablePageState extends State<AdvanceDataTablePage> {
  late final PlexWidgetController<List<List<PlexDataTableValueCell>>?>
  _controller;

  @override
  void initState() {
    super.initState();
    _controller = PlexWidgetController<List<List<PlexDataTableValueCell>>?>(
      data: galleryEmployees
          .take(12)
          .map(
            (GalleryEmployee e) => <PlexDataTableValueCell>[
              PlexDataTableValueCell.text('Id', e.id, numberField: true),
              PlexDataTableValueCell.text('Name', e.fullName),
              PlexDataTableValueCell.text('Role', e.role),
              PlexDataTableValueCell.text('Status', e.status),
            ],
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexAdvanceDataTable',
      description:
          'Deprecated Syncfusion wrapper. Prefer PlexDataGrid for new screens.',
      group: 'Legacy',
      children: <Widget>[
        DemoSection(
          title: 'Deprecated table',
          child: SizedBox(
            height: 420,
            child: PlexAdvanceDataTable(
              title: 'Employees',
              columns: <PlexDataTableHeaderCell>[
                PlexDataTableHeaderCell.text('Id'),
                PlexDataTableHeaderCell.text('Name'),
                PlexDataTableHeaderCell.text('Role'),
                PlexDataTableHeaderCell.text('Status'),
              ],
              controller: _controller,
            ),
          ),
        ),
      ],
    );
  }
}

class InputWidgetPage extends StatefulWidget {
  const InputWidgetPage({super.key});

  @override
  State<InputWidgetPage> createState() => _InputWidgetPageState();
}

class _InputWidgetPageState extends State<InputWidgetPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexInputWidget',
      description:
          'Deprecated all-in-one field. Prefer the PlexFormField family.',
      group: 'Legacy',
      children: <Widget>[
        DemoSection(
          title: 'Deprecated input',
          child: PlexInputWidget<String>(
            title: 'Legacy name',
            type: PlexInputWidgetType.typeInput,
            inputController: _controller,
          ),
        ),
      ],
    );
  }
}
