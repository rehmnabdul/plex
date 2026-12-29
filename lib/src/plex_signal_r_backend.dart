/// Platform SignalR transport used by [PlexSignalR].
abstract class PlexSignalRBackend {
  Future<void> start();

  Future<Object?> invoke(String name, List<Object>? arguments);
}
