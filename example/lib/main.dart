import 'package:material_ui/material_ui.dart';
import 'package:plex_app/app/gallery_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerGalleryDependencies();
  runApp(buildGalleryApp());
}
