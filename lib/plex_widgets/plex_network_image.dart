/// Network image widget that caches on IO and uses [Image.network] on web.
library;

export 'package:plex/src/plex_network_image_web.dart'
    if (dart.library.io) 'package:plex/src/plex_network_image_io.dart';
