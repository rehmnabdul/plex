import 'package:plex/plex_user.dart';
import 'package:plex_app/app/gallery_routes.dart';

class GalleryUser extends PlexUser {
  GalleryUser({required this.email, required this.userName, this.rules});

  final String email;
  final String userName;
  final List<String>? rules;

  factory GalleryUser.fromJson(Map<String, dynamic> map) {
    return GalleryUser(
      userName: map['userName'] as String? ?? 'Gallery User',
      email: map['email'] as String? ?? 'gallery@plex.dev',
      rules: (map['rules'] as List<dynamic>?)?.cast<String>(),
    );
  }

  @override
  String? getPictureUrl() {
    return 'https://images.pexels.com/photos/631317/pexels-photo-631317.jpeg';
  }

  @override
  String getLoggedInEmail() => email;

  @override
  List<String>? getLoggedInRules() => rules;

  @override
  String getLoggedInUsername() => userName;

  @override
  String getLoggedInFullName() => userName;

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userName': userName,
      'email': email,
      'rules': rules,
    };
  }

  @override
  String? getInitialPath() => GalleryRoutes.catalog;
}
