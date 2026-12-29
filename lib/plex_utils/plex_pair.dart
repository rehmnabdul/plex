/// Pair of values used by Plex form and selection helpers.
class PlexPair<T1, T2> {
  final T1 first;
  final T2 second;

  PlexPair.create(this.first, this.second);
}

/// Triple of values used by Plex form and selection helpers.
class PlexTriplet<T1, T2, T3> {
  final T1 first;
  final T2 second;
  final T2 third;

  PlexTriplet.create(this.first, this.second, this.third);
}
