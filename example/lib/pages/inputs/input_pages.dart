import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_utils/plex_messages.dart';
import 'package:plex/plex_widget.dart';
import 'package:plex/plex_widgets/plex_date_picker_widget.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex/plex_widgets/plex_selection_list.dart';
import 'package:plex_app/data/gallery_sample_data.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class FormFieldInputPage extends StatefulWidget {
  const FormFieldInputPage({super.key});

  @override
  State<FormFieldInputPage> createState() => _FormFieldInputPageState();
}

class _FormFieldInputPageState extends State<FormFieldInputPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final PlexWidgetController<String?> _error = PlexWidgetController<String?>();

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexFormFieldInput',
      description:
          'Text, password, multiline, icons, length, and error states.',
      group: 'Inputs',
      children: <Widget>[
        DemoSection(
          title: 'Text and password',
          child: Column(
            children: <Widget>[
              PlexFormFieldInput(
                properties: const PlexFormFieldGeneric(
                  title: 'Full name',
                  helperText: 'Required',
                ),
                inputController: _name,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              PlexFormFieldInput(
                properties: const PlexFormFieldGeneric(title: 'Password'),
                inputController: _password,
                isPassword: true,
                suffixIcon: const Icon(Icons.lock_outline),
              ),
              PlexFormFieldInput(
                properties: const PlexFormFieldGeneric(title: 'Notes'),
                inputController: _notes,
                minLines: 3,
                maxLines: 5,
                maxInputLength: 120,
              ),
              PlexFormFieldInput(
                properties: const PlexFormFieldGeneric(title: 'Email'),
                errorController: _error,
                inputOnChange: (String value) {
                  _error.setValue(
                    value.contains('@') ? null : 'Enter a valid email',
                  );
                },
              ),
              const PlexFormFieldInput(
                properties: PlexFormFieldGeneric(
                  title: 'Disabled',
                  enabled: false,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FormFieldDatePage extends StatefulWidget {
  const FormFieldDatePage({super.key});

  @override
  State<FormFieldDatePage> createState() => _FormFieldDatePageState();
}

class _FormFieldDatePageState extends State<FormFieldDatePage> {
  final PlexWidgetController<DateTime?> _date =
      PlexWidgetController<DateTime?>();
  final PlexWidgetController<DateTime?> _time =
      PlexWidgetController<DateTime?>();
  final PlexWidgetController<DateTime?> _dateTime =
      PlexWidgetController<DateTime?>();

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexFormFieldDate',
      description: 'Date, time, and date-time pickers with optional bounds.',
      group: 'Inputs',
      children: <Widget>[
        DemoSection(
          title: 'Picker modes',
          child: Column(
            children: <Widget>[
              PlexFormFieldDate(
                type: PlexFormFieldDateType.typeDate,
                properties: const PlexFormFieldGeneric(title: 'Start date'),
                selectionController: _date,
                minDatetime: DateTime(2024),
                maxDatetime: DateTime(2028),
              ),
              PlexFormFieldDate(
                type: PlexFormFieldDateType.typeTime,
                properties: const PlexFormFieldGeneric(title: 'Start time'),
                selectionController: _time,
              ),
              PlexFormFieldDate(
                type: PlexFormFieldDateType.typeDateTime,
                properties: const PlexFormFieldGeneric(title: 'Appointment'),
                selectionController: _dateTime,
                cancellable: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FormFieldDropdownPage extends StatefulWidget {
  const FormFieldDropdownPage({super.key});

  @override
  State<FormFieldDropdownPage> createState() => _FormFieldDropdownPageState();
}

class _FormFieldDropdownPageState extends State<FormFieldDropdownPage> {
  final PlexWidgetController<String?> _country =
      PlexWidgetController<String?>();

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexFormFieldDropdown',
      description:
          'Single-select field that opens a searchable selection sheet.',
      group: 'Inputs',
      children: <Widget>[
        DemoSection(
          title: 'Country',
          child: PlexFormFieldDropdown<String>(
            properties: const PlexFormFieldGeneric(title: 'Country'),
            dropdownItems: galleryCountries,
            dropdownSelectionController: _country,
            showClearButton: true,
            dropdownItemAsString: (dynamic item) => item.toString(),
          ),
        ),
      ],
    );
  }
}

class FormFieldMultiSelectPage extends StatefulWidget {
  const FormFieldMultiSelectPage({super.key});

  @override
  State<FormFieldMultiSelectPage> createState() =>
      _FormFieldMultiSelectPageState();
}

class _FormFieldMultiSelectPageState extends State<FormFieldMultiSelectPage> {
  final PlexWidgetController<List<String>?> _roles =
      PlexWidgetController<List<String>?>(data: <String>['Engineer']);

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexFormFieldMultiSelect',
      description: 'Multi-select field with an initial selection.',
      group: 'Inputs',
      children: <Widget>[
        DemoSection(
          title: 'Roles',
          child: PlexFormFieldMultiSelect<String>(
            properties: const PlexFormFieldGeneric(title: 'Roles'),
            dropdownItems: galleryRoles,
            multiInitialSelection: const <String>['Engineer'],
            multiSelectionController: _roles,
            dropdownItemAsString: (dynamic item) => item.toString(),
          ),
        ),
      ],
    );
  }
}

class FormFieldAutoCompletePage extends StatelessWidget {
  const FormFieldAutoCompletePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexFormFieldAutoComplete',
      description: 'Query-driven picker with optional barcode scanning.',
      group: 'Inputs',
      children: <Widget>[
        DemoSection(
          title: 'Employee search',
          child: PlexFormFieldAutoComplete<String>(
            properties: const PlexFormFieldGeneric(title: 'Employee'),
            showBarCode: true,
            inputDelay: 200,
            dropdownItemAsString: (dynamic item) => item.toString(),
            autoCompleteItems: (String query) async {
              await Future<void>.delayed(const Duration(milliseconds: 150));
              return galleryEmployees
                  .map((GalleryEmployee e) => e.fullName)
                  .where(
                    (String name) =>
                        name.toLowerCase().contains(query.toLowerCase()),
                  )
                  .toList();
            },
          ),
        ),
      ],
    );
  }
}

class DatePickerWidgetPage extends StatefulWidget {
  const DatePickerWidgetPage({super.key});

  @override
  State<DatePickerWidgetPage> createState() => _DatePickerWidgetPageState();
}

class _DatePickerWidgetPageState extends State<DatePickerWidgetPage> {
  DateTime? _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexDatePickerWidget',
      description: 'Compact date field used by older Plex screens.',
      group: 'Inputs',
      children: <Widget>[
        DemoSection(
          title: 'Selected date',
          subtitle: _selected?.toIso8601String() ?? 'None',
          child: PlexDatePickerWidget(
            startDate: _selected,
            onDateSelected: (DateTime? value) {
              setState(() => _selected = value);
            },
          ),
        ),
      ],
    );
  }
}

class SelectionListsPage extends StatelessWidget {
  const SelectionListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'Selection lists',
      description: 'showPlexSelectionList, showPlexMultiSelection, autocomplete, and generic bottom sheets.',
      group: 'Inputs',
      children: <Widget>[
        DemoSection(
          title: 'Sheets',
          child: Column(
            children: <Widget>[
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Single select'),
                buttonClick: () {
                  showPlexSelectionList<String>(
                    context,
                    items: galleryCountries,
                    itemText: (String item) => item,
                    onSelect: (String item) => context.showMessage(item),
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Multi select'),
                buttonType: PlexButtonType.outlined,
                buttonClick: () {
                  showPlexMultiSelection<String>(
                    context,
                    items: galleryRoles,
                    itemText: (String item) => item,
                    onSelect: (List<String> items) =>
                        context.showMessage(items.join(', ')),
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Autocomplete'),
                buttonType: PlexButtonType.filledTonal,
                buttonClick: () {
                  showPlexAutoCompleteSelectionList<String>(
                    context,
                    minQueryLength: 1,
                    itemText: (String item) => item,
                    asyncItems: (String query) async => galleryCountries
                        .where(
                          (String c) =>
                              c.toLowerCase().contains(query.toLowerCase()),
                        )
                        .toList(),
                    onSelect: (String item) => context.showMessage(item),
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Generic sheet'),
                buttonType: PlexButtonType.text,
                buttonClick: () {
                  showPlexBottomSheet(
                    context: context,
                    title: 'Gallery sheet',
                    builder: () => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Custom bottom sheet content.'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
