import 'package:equatable/equatable.dart';
import 'package:smartway/features/navigation/models/navigation_session_model.dart';

/// Full status vocabulary for future extension.
///
/// Not all values are used in Phase 5 — they serve as placeholders
/// so the enum never needs to be renamed in a breaking way later.
enum NavigationSessionStatus {
  idle,
  preparing,
  navigating,
  paused,
  completed,
  cancelled,
  rerouting,
  lostPosition,
}

// ─────────────────────────────────────────────────────────────────────────────

sealed class NavigationSessionState extends Equatable {
  const NavigationSessionState();

  /// Convenience flag used by the UI layer to query "is anything active?"
  /// without needing exhaustive type-checks everywhere.
  bool get isActive => false;

  @override
  List<Object?> get props => [];
}

// ─── Concrete states ──────────────────────────────────────────────────────────

/// Default state. Also the state after a session is cancelled.
final class NavigationSessionIdle extends NavigationSessionState {
  const NavigationSessionIdle();
}

/// Brief transitional state that lets the UI play an entrance animation
/// before the full session data is ready.
///
/// Phase 5 transitions directly Idle → Active.
/// Preparing is included so future sprints can introduce async preparation
/// (e.g., downloading offline map tiles) without a schema change.
final class NavigationSessionPreparing extends NavigationSessionState {
  const NavigationSessionPreparing({required this.destinationName});

  final String destinationName;

  @override
  List<Object?> get props => [destinationName];
}

/// The user is actively navigating. All session data is available.
final class NavigationSessionActive extends NavigationSessionState {
  const NavigationSessionActive({required this.session});

  final NavigationSession session;

  @override
  bool get isActive => true;

  @override
  List<Object?> get props => [session];
}

/// Session ended because the user arrived at the destination.
/// Reserved for a future sprint — not yet reachable in Phase 5.
final class NavigationSessionCompleted extends NavigationSessionState {
  const NavigationSessionCompleted({required this.session});

  final NavigationSession session;

  @override
  List<Object?> get props => [session];
}
