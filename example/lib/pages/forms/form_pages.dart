import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_screens/plex_screen.dart';
import 'package:plex/plex_utils/plex_messages.dart';
import 'package:plex/plex_widgets/plex_form.dart';
import 'package:plex_app/data/gallery_sample_data.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class GalleryPersonForm extends PlexForm {
  GalleryPersonForm();

  String name = 'Amina Khan';
  int age = 29;
  DateTime dob = DateTime(1996, 4, 12);
  String country = 'Pakistan';
  List<String> roles = <String>['Engineer'];

  @override
  List<PlexFormField> getFields(State<StatefulWidget> context) {
    return <PlexFormField>[
      PlexFormField.input(
        title: 'Name',
        initialValue: name,
        type: String,
        onChange: (dynamic value) => name = value?.toString() ?? '',
      ),
      PlexFormField.input(
        title: 'Age',
        initialValue: age,
        type: int,
        onChange: (dynamic value) => age = value as int? ?? 0,
      ),
      PlexFormField.input(
        title: 'Date of birth',
        initialValue: dob,
        type: DateTime,
        onChange: (dynamic value) => dob = value as DateTime? ?? dob,
      ),
      PlexFormField.dropDown(
        title: 'Country',
        initialValue: country,
        items: galleryCountries,
        itemAsString: (dynamic item) => item.toString(),
        onChange: (dynamic value) => country = value?.toString() ?? country,
      ),
      PlexFormField.multiselect(
        title: 'Roles',
        initialSelection: roles,
        items: galleryRoles,
        itemAsString: (dynamic item) => item.toString(),
        onChange: (dynamic value) {
          roles = (value as List<dynamic>).cast<String>();
        },
      ),
    ];
  }
}

class FormWidgetPage extends StatefulWidget {
  const FormWidgetPage({super.key});

  @override
  State<FormWidgetPage> createState() => _FormWidgetPageState();
}

class _FormWidgetPageState extends State<FormWidgetPage> {
  final GalleryPersonForm _form = GalleryPersonForm();
  String _result = 'Submit the form to see the model values.';

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexFormWidget',
      description: 'Model-driven form built from PlexForm field descriptors.',
      group: 'Forms',
      children: <Widget>[
        DemoSection(
          title: 'Employee form',
          child: SizedBox(
            height: 520,
            child: PlexFormWidget<GalleryPersonForm>(
              entity: _form,
              onSubmit: (GalleryPersonForm entity) {
                setState(() {
                  _result =
                      '${entity.name}, ${entity.age}, ${entity.country}, ${entity.roles.join(', ')}';
                });
                context.showMessage('Form submitted');
              },
            ),
          ),
        ),
        DemoSection(title: 'Last submit', child: Text(_result)),
      ],
    );
  }
}

class FormLoadingPage extends PlexScreen {
  const FormLoadingPage({super.key}) : super(useScaffold: false);

  @override
  PlexState<FormLoadingPage> createState() => _FormLoadingPageState();
}

class _FormLoadingPageState extends PlexState<FormLoadingPage> {
  @override
  Widget buildBody() {
    return GalleryPage(
      title: 'PlexScreen loading',
      description: 'showLoading and hideLoading overlay from PlexScreen.',
      group: 'Loading',
      children: <Widget>[
        DemoSection(
          title: 'Overlay',
          child: ElevatedButton(
            onPressed: () async {
              showLoading();
              await Future<void>.delayed(const Duration(seconds: 1));
              hideLoading();
            },
            child: const Text('Show loading for 1s'),
          ),
        ),
      ],
    );
  }
}
