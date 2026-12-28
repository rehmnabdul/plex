# Forms

Prefer **`PlexFormField*`** widgets for new screens. `PlexForm` + `PlexFormWidget` generate fields from a model. `PlexLookup` / `PlexTag` / `PlexTagInput` are separate widgets (not `PlexFormField*`). `PlexInputWidget` is **deprecated**.

**Interloop Design** is not in the pub package.

## Source

| Type | Repo path | GitHub (`feature/ui-revamp`) |
| --- | --- | --- |
| `PlexFormFieldInput`, `Date`, `Dropdown`, `MultiSelect`, `AutoComplete`, `Checkbox`, `Switch`, `Button`, `PlexFormFieldGeneric`, `PlexFormFieldDateType`, `PlexButtonType`, `PlexButtonSize` | `lib/plex_widgets/plex_form_field_widgets.dart` | [plex_form_field_widgets.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_form_field_widgets.dart) |
| `PlexForm`, `PlexFormField`, `PlexFormWidget` | `lib/plex_widgets/plex_form.dart` | [plex_form.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_form.dart) |
| `PlexInputWidget` (deprecated) | `lib/plex_widgets/plex_input_widget.dart` | [plex_input_widget.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_input_widget.dart) |
| `PlexLookup` | `lib/plex_widgets/plex_lookup.dart` | [plex_lookup.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_lookup.dart) |
| `PlexTag`, `PlexTagInput` | `lib/plex_widgets/plex_tag.dart` | [plex_tag.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_tag.dart) |
| `PlexDatePickerWidget` | `lib/plex_widgets/plex_date_picker_widget.dart` | [plex_date_picker_widget.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_date_picker_widget.dart) |
| `PlexSelectionList` | `lib/plex_widgets/plex_selection_list.dart` | [plex_selection_list.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_selection_list.dart) |

Example screens:

- [`example/lib/screens/ui_kit_forms_screen.dart`](../../example/lib/screens/ui_kit_forms_screen.dart)
- [`example/lib/screens/ui_kit_lookup_tags_screen.dart`](../../example/lib/screens/ui_kit_lookup_tags_screen.dart)
- [`example/lib/screens/all_inputs_screen.dart`](../../example/lib/screens/all_inputs_screen.dart)
- [`example/lib/screens/home_screen.dart`](../../example/lib/screens/home_screen.dart) — `PlexFormWidget`

## 1. Shared field chrome

```dart
const PlexFormFieldGeneric({
  this.title,
  this.enabled = true,
  this.helperText,
  this.useMargin = true,
  this.cornerRadius = PlexDim.small,
  this.margin = const EdgeInsets.symmetric(
    horizontal: PlexDim.medium,
    vertical: PlexDim.small,
  ),
});

const PlexFormFieldGeneric.empty();
const PlexFormFieldGeneric.title(this.title);
```

## 2. Input

```dart
PlexFormFieldInput(
  properties: const PlexFormFieldGeneric.title('Email'),
  inputHint: 'name@company.com',
  inputController: emailController,
  inputKeyboardType: TextInputType.emailAddress, // default TextInputType.name
  isPassword: false,
  maxInputLength: 80,
  errorController: errorController, // PlexWidgetController, data shown as errorText
)
```

No required constructor args besides optional `properties`.

## 3. Date / time

```dart
enum PlexFormFieldDateType { typeDate, typeTime, typeDateTime }

PlexFormFieldDate(
  type: PlexFormFieldDateType.typeDate, // required
  properties: const PlexFormFieldGeneric.title('Due'),
  selectionController: dateController, // PlexWidgetController<DateTime?>
  cancellable: true,
  minDatetime: DateTime(2020),
  maxDatetime: DateTime(2030),
  onSelect: (item) {},
)
```

## 4. Dropdown, multi-select, autocomplete

```dart
PlexFormFieldDropdown<String>(
  properties: const PlexFormFieldGeneric.title('Warehouse'),
  dropdownItems: const ['A', 'B'],
  initialSelection: 'A',
  noDataText: 'N/A',
  showClearButton: false,
  dropdownItemAsString: (item) => item.toString(),
  dropdownItemOnSelect: (item) {},
)

PlexFormFieldMultiSelect<String>(
  properties: const PlexFormFieldGeneric.title('Tags'),
  dropdownItems: const ['rush', 'hold'],
  multiInitialSelection: const ['rush'],
  multiSelectionController: multiController,
)

PlexFormFieldAutoComplete<String>(
  properties: const PlexFormFieldGeneric.title('SKU'),
  autoCompleteItems: (query) async => ['A-$query'],
  inputDelay: 1000,
  showBarCode: false,
  noDataText: 'N/A',
)
```

Dropdowns also accept `dropdownAsyncItems`, `dropdownOnSearch`, `dropdownItemWidget`, `dropDownLeadingIcon`, `dropdownCustomOnTap`.

## 5. Checkbox and switch

```dart
PlexFormFieldCheckbox(
  properties: const PlexFormFieldGeneric.title('Active'),
  value: false, // default
  tristate: false,
  onChanged: (v) {},
)

PlexFormFieldSwitch(
  properties: const PlexFormFieldGeneric.title('Notify'),
  value: false, // default; non-nullable bool
  onChanged: (v) {},
)
```

## 6. Button

```dart
enum PlexButtonType { elevated, text, outlined, filled, filledTonal, ink, danger }
enum PlexButtonSize { sm, md, lg } // default md (~40px)

PlexFormFieldButton(
  properties: const PlexFormFieldGeneric(title: 'Save', useMargin: false),
  buttonType: PlexButtonType.filled, // default elevated
  size: PlexButtonSize.md,
  loading: false,
  expanded: false,
  buttonIcon: const Icon(Icons.save),
  buttonClick: () {},
)
```

## 7. Lookup and tags

Not form-field subclasses. Searchable picker and chip input:

```dart
PlexLookup<String>(
  items: const ['Ada', 'Linus'],
  labelOf: (s) => s,
  hint: 'Search', // default
  label: 'Owner',
  enabled: true,
  value: selected,
  onChanged: (v) {},
)

PlexTag(label: 'rush', selected: false, onDeleted: () {})

PlexTagInput(
  tags: const ['rush'],
  hint: 'Add tag', // default
  onChanged: (tags) {},
)
```

`PlexLookup` opens a dialog on wide layouts and a bottom sheet when width `< 640`.

## 8. Model-driven `PlexFormWidget`

```dart
class Customer implements PlexForm {
  String name = '';
  DateTime? due;

  @override
  List<PlexFormField> getFields(State<StatefulWidget> context) {
    return [
      PlexFormField.input(
        title: 'name',
        type: String,
        initialValue: name,
        onChange: (v) => name = v?.toString() ?? '',
      ),
      PlexFormField.dateTime(
        title: 'due',
        onChange: (v) => due = v as DateTime?,
      ),
    ];
  }
}

PlexFormWidget<Customer>(
  entity: Customer(),
  onSubmit: (customer) {},
)
```

`PlexFormField` factories that exist: `.input`, `.dropDown`, `.multiselect`, `.dateTime`. Constants `TYPE_DATE` / `TYPE_TIME` exist but have no dedicated factory; `.dateTime` sets `TYPE_DATETIME` and renders `PlexFormFieldDateType.typeDateTime`.

`PlexFormWidget` maps `bool` inputs to a true/false dropdown (not `PlexFormFieldCheckbox`).

## 9. Small form (copy-paste)

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex/plex_widgets/plex_lookup.dart';
import 'package:plex/plex_widgets/plex_tag.dart';

class TicketForm extends StatefulWidget {
  const TicketForm({super.key});

  @override
  State<TicketForm> createState() => _TicketFormState();
}

class _TicketFormState extends State<TicketForm> {
  final TextEditingController title = TextEditingController();
  bool urgent = false;
  String? owner;
  List<String> tags = <String>[];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PlexFormFieldInput(
          properties: const PlexFormFieldGeneric.title('Title'),
          inputController: title,
        ),
        PlexFormFieldCheckbox(
          properties: const PlexFormFieldGeneric.title('Urgent'),
          value: urgent,
          onChanged: (v) => setState(() => urgent = v ?? false),
        ),
        PlexLookup<String>(
          items: const ['Ada', 'Linus'],
          labelOf: (s) => s,
          label: 'Owner',
          value: owner,
          onChanged: (v) => setState(() => owner = v),
        ),
        PlexTagInput(
          tags: tags,
          onChanged: (next) => setState(() => tags = next),
        ),
        PlexFormFieldButton(
          properties: const PlexFormFieldGeneric.title('Submit'),
          buttonType: PlexButtonType.filled,
          buttonClick: () {},
        ),
      ],
    );
  }
}
```

## 10. Legacy date picker

Prefer `PlexFormFieldDate`. `PlexDatePickerWidget` still exists:

```dart
PlexDatePickerWidget(
  startDate: DateTime.now(), // required (nullable DateTime?)
  onDateSelected: (date) {}, // required
  enabled: true,
  removePadding: false,
)
```

## Gotchas

- Do not use `PlexInputWidget` for new work.
- `PlexFormFieldSwitch.value` is `bool`, not `bool?`.
- `PlexFormField.dropDown` / `.multiselect` throw if both `items` and `itemsAsync` are null.
