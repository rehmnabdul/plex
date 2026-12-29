import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_messages.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex/plex_widgets/plex_info_dialog.dart';
import 'package:plex/plex_widgets/plex_info_sheet.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class InfoSheetPage extends StatelessWidget {
  const InfoSheetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return GalleryPage(
      title: 'PlexInfoSheet',
      description: 'Configurable bottom sheet for info, error, alert, and custom actions.',
      group: 'Feedback',
      children: <Widget>[
        DemoSection(
          title: 'Variants',
          child: Column(
            children: <Widget>[
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Info'),
                buttonClick: () {
                  PlexInfoSheet.show(
                    context: context,
                    title: 'Information',
                    message: 'The record was saved.',
                    icon: Icon(Icons.info, color: colors.statusInfo, size: 48),
                    type: PlexInfoSheetType.info,
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Error'),
                buttonType: PlexButtonType.outlined,
                buttonClick: () {
                  PlexInfoSheet.show(
                    context: context,
                    title: 'Error',
                    message: 'The request failed.',
                    icon: Icon(
                      Icons.error,
                      color: colors.statusDanger,
                      size: 48,
                    ),
                    type: PlexInfoSheetType.error,
                    showCancel: true,
                    okLabel: 'Retry',
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Alert'),
                buttonType: PlexButtonType.filledTonal,
                buttonClick: () {
                  PlexInfoSheet.show(
                    context: context,
                    title: 'Confirm',
                    message: 'Delete this draft?',
                    icon: Icon(
                      Icons.warning,
                      color: colors.statusWarning,
                      size: 48,
                    ),
                    type: PlexInfoSheetType.alert,
                    showCancel: true,
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Custom actions'),
                buttonType: PlexButtonType.text,
                buttonClick: () {
                  PlexInfoSheet.show(
                    context: context,
                    title: 'Custom',
                    message: 'Choose an action.',
                    showOk: false,
                    actions: <PlexInfoSheetAction>[
                      PlexInfoSheetAction(
                        label: 'Archive',
                        onPressed: () async => true,
                      ),
                      PlexInfoSheetAction(
                        label: 'Share',
                        onPressed: () async => true,
                      ),
                    ],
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

class InfoDialogPage extends StatelessWidget {
  const InfoDialogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return GalleryPage(
      title: 'PlexInfoDialog',
      description:
          'Configurable dialog with info, error, alert, and custom content.',
      group: 'Feedback',
      children: <Widget>[
        DemoSection(
          title: 'Variants',
          child: Column(
            children: <Widget>[
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Info dialog'),
                buttonClick: () {
                  PlexInfoDialog.show(
                    context: context,
                    title: 'Saved',
                    message: 'The employee record is up to date.',
                    icon: Icon(Icons.check_circle, color: colors.statusSuccess),
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Confirm dialog'),
                buttonType: PlexButtonType.outlined,
                buttonClick: () {
                  PlexInfoDialog.show(
                    context: context,
                    title: 'Discard changes?',
                    message: 'Unsaved edits will be lost.',
                    type: PlexInfoDialogType.alert,
                    showCancel: true,
                  );
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Custom content'),
                buttonType: PlexButtonType.text,
                buttonClick: () {
                  PlexInfoDialog.show(
                    context: context,
                    title: 'Details',
                    message: 'Custom content sits below the message.',
                    customContent: const Text(
                      'Order ORD-1000 is ready to ship.',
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

class ToastsPage extends StatelessWidget {
  const ToastsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'Toasts',
      description: 'showMessage, showMessageError, and showSnackBar across types and styles.',
      group: 'Feedback',
      children: <Widget>[
        DemoSection(
          title: 'Types',
          child: VariantRow(
            children: <Widget>[
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Info'),
                buttonClick: () => context.showMessage('Info toast'),
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Success'),
                buttonType: PlexButtonType.outlined,
                buttonClick: () =>
                    context.showMessage('Saved', type: MessageType.success),
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Warning'),
                buttonType: PlexButtonType.filledTonal,
                buttonClick: () => context.showMessage(
                  'Check the form',
                  type: MessageType.warning,
                ),
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Error'),
                buttonType: PlexButtonType.text,
                buttonClick: () => context.showMessageError('Request failed'),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Styles and snackbar',
          child: VariantRow(
            children: <Widget>[
              for (final MessageStyle style in <MessageStyle>[
                MessageStyle.minimal,
                MessageStyle.fillColored,
                MessageStyle.flatColored,
                MessageStyle.flat,
                MessageStyle.simple,
              ])
                PlexFormFieldButton(
                  properties: PlexFormFieldGeneric(title: style.style.name),
                  buttonType: PlexButtonType.outlined,
                  buttonClick: () =>
                      context.showMessage('Styled toast', style: style),
                ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'SnackBar'),
                buttonClick: () => context.showSnackBar('SnackBar message'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
