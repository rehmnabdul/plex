import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_charts/plex_chart_gant.dart';
import 'package:plex/plex_scanner.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_routing.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex/plex_widgets/plex_network_image.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class NetworkImagePage extends StatelessWidget {
  const NetworkImagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexNetworkImage',
      description: 'Network image with progress and error builders.',
      group: 'Media',
      children: <Widget>[
        DemoSection(
          title: 'Success and error',
          child: VariantRow(
            children: <Widget>[
              SizedBox(
                width: 160,
                height: 120,
                child: PlexNetworkImage(
                  imageUrl: 'https://images.pexels.com/photos/631317/pexels-photo-631317.jpeg',
                  progressIndicatorBuilder: (context, url, progress) {
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
              SizedBox(
                width: 160,
                height: 120,
                child: PlexNetworkImage(
                  imageUrl: 'https://invalid.example/missing.png',
                  errorWidget: (context, url, error) {
                    return const Center(child: Icon(Icons.broken_image));
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class GanttPage extends StatelessWidget {
  const GanttPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    final DateTime start = DateTime(2024, 6, 1, 8);
    final DateTime end = DateTime(2024, 6, 1, 20);
    return GalleryPage(
      title: 'PlexChartGant',
      description: 'Time-based Gantt chart for a single workday.',
      group: 'Media',
      children: <Widget>[
        DemoSection(
          title: 'Release plan',
          child: SizedBox(
            height: 280,
            child: PlexChartGant(
              chartStart: start,
              chartEnd: end,
              pixelsPerHour: 48,
              rowHeight: 44,
              barHeight: 28,
              tasks: <GantTask>[
                GantTask(
                  id: '1',
                  title: 'Design',
                  start: DateTime(2024, 6, 1, 9),
                  end: DateTime(2024, 6, 1, 12),
                  color: colors.brandPrimary,
                ),
                GantTask(
                  id: '2',
                  title: 'Development',
                  start: DateTime(2024, 6, 1, 12),
                  end: DateTime(2024, 6, 1, 16),
                  color: colors.statusSuccess,
                ),
                GantTask(
                  id: '3',
                  title: 'Testing',
                  start: DateTime(2024, 6, 1, 15),
                  end: DateTime(2024, 6, 1, 18),
                  color: colors.statusWarning,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  String? _code;

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexScanner',
      description: 'Full-screen QR and barcode camera scanner.',
      group: 'Media',
      children: <Widget>[
        DemoSection(
          title: 'Scan',
          subtitle: _code ?? 'No code scanned yet',
          child: PlexFormFieldButton(
            properties: const PlexFormFieldGeneric(title: 'Open scanner'),
            buttonIcon: const Icon(Icons.qr_code_scanner),
            buttonClick: () async {
              final dynamic result = await Plex.to(const PlexScanner());
              if (result != null && mounted) {
                setState(() => _code = result.toString());
              }
            },
          ),
        ),
      ],
    );
  }
}
