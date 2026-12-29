# Plex forms and inputs

Use the `PlexFormField*` widgets for new screens. `PlexFormWidget` builds a form from a `PlexForm` model. `PlexInputWidget` is legacy.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_widgets/plex_form.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex/plex_widgets/plex_date_picker_widget.dart';
import 'package:plex/plex_widgets/plex_selection_list.dart';
```

Shared chrome lives on `PlexFormFieldGeneric`: `title`, `enabled`, `helperText`, `useMargin`, `margin`, `cornerRadius`.

## Text input

```dart
PlexFormFieldInput(
  properties: const PlexFormFieldGeneric(title: 'Username'),
  inputController: usernameController,
  isPassword: false,
  inputOnChange: (value) {},
)
```

Also: `inputHint`, `inputKeyboardType`, `maxInputLength`, `maxLines` / `minLines`, `prefixIcon`, `suffixIcon`, `errorController`.

## Date and time

```dart
PlexFormFieldDate(
  type: PlexFormFieldDateType.typeDate, // typeTime, typeDateTime
  properties: const PlexFormFieldGeneric(title: 'Start'),
  onSelect: (value) {},
)
```

`PlexDatePickerWidget` is the compact date field:

```dart
PlexDatePickerWidget(
  startDate: DateTime.now(),
  onDateSelected: (date) {},
)
```

## Dropdown, multi-select, autocomplete

```dart
PlexFormFieldDropdown<String>(
  properties: const PlexFormFieldGeneric(title: 'Country'),
  dropdownItems: const ['Pakistan', 'UAE'],
  dropdownItemOnSelect: (item) {},
)

PlexFormFieldMultiSelect<String>(
  properties: const PlexFormFieldGeneric(title: 'Roles'),
  dropdownItems: const ['Engineer', 'Manager'],
)

PlexFormFieldAutoComplete<String>(
  properties: const PlexFormFieldGeneric(title: 'Customer'),
  autoCompleteItems: (query) async => ['Ada', 'Linus'],
)
```

Dropdown and multi-select also accept `dropdownAsyncItems`. Autocomplete uses `autoCompleteItems(query)` and optional `showBarCode`.

## Selection sheets

```dart
await showPlexSelectionList<String>(
  context,
  items: const ['A', 'B', 'C'],
  itemText: (item) => item,
  onSelect: (item) {},
);

await showPlexMultiSelection<String>(
  context,
  items: const ['A', 'B'],
  itemText: (item) => item,
  onSelect: (items) {},
);
```

## Model-driven form

```dart
class EmployeeForm extends PlexForm {
  String name = '';

  @override
  List<PlexFormField> getFields(State<StatefulWidget> context) => [
    PlexFormField.input(
      title: 'Name',
      type: String,
      onChange: (value) => name = value?.toString() ?? '',
    ),
  ];
}

PlexFormWidget<EmployeeForm>(
  entity: EmployeeForm(),
  onSubmit: (form) {},
)
```

`PlexFormField` constructors: `input`, `dropDown`, `multiselect`, `dateTime`. Date/time input fields use `PlexFormField.input` with `type: DateTime`.

## Legacy

`PlexInputWidget` is deprecated. Prefer the field widgets above.

## Example app

Gallery: **Inputs** (`/inputs/...`) and **Forms → PlexFormWidget** (`/forms/form-widget`).

## Gotchas

- Give `PlexFormWidget` a bounded height. The gallery uses `SizedBox(height: 520)`.
- Dropdown / multi-select need `dropdownItems` or `dropdownAsyncItems`.
- Default field margin is horizontal 16 / vertical 8. Set `useMargin: false` in tight toolbars.
