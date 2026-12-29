import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_utils/plex_messages.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex/plex_widgets/plex_icon_button.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class FormFieldButtonPage extends StatelessWidget {
  const FormFieldButtonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexFormFieldButton',
      description: 'Labeled and icon buttons in the Plex form-field family.',
      group: 'Buttons',
      children: <Widget>[
        DemoSection(
          title: 'Variants',
          child: Column(
            children: <Widget>[
              for (final PlexButtonType type in PlexButtonType.values)
                PlexFormFieldButton(
                  properties: PlexFormFieldGeneric(title: type.name),
                  buttonType: type,
                  buttonClick: () => context.showMessage(type.name),
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Icon and disabled',
          child: Column(
            children: <Widget>[
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Save'),
                buttonIcon: const Icon(Icons.save_outlined),
                buttonClick: () => context.showMessage('Saved'),
              ),
              const PlexFormFieldButton(
                properties: PlexFormFieldGeneric(
                  title: 'Disabled',
                  enabled: false,
                ),
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric.empty(),
                buttonIcon: const Icon(Icons.add),
                buttonClick: () => context.showMessage('Icon button'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class IconButtonPage extends StatelessWidget {
  const IconButtonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexIconButton',
      description:
          'Square toolbar icon button with ghost, solid, and outline variants.',
      group: 'Buttons',
      children: <Widget>[
        DemoSection(
          title: 'Variants and sizes',
          child: VariantRow(
            children: <Widget>[
              for (final PlexIconButtonVariant variant
                  in PlexIconButtonVariant.values)
                for (final PlexButtonSize size in PlexButtonSize.values)
                  PlexIconButton(
                    icon: const Icon(Icons.tune),
                    variant: variant,
                    size: size,
                    label: '${variant.name} ${size.name}',
                    onPressed: () =>
                        context.showMessage('${variant.name} ${size.name}'),
                  ),
              const PlexIconButton(
                icon: Icon(Icons.block),
                enabled: false,
                label: 'Disabled',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
