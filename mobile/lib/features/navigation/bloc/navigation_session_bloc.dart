import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_event.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_state.dart';
import 'package:smartway/features/navigation/models/navigation_session_model.dart';

/// Owns the lifecycle of a single indoor navigation session.
///
/// Deliberately has zero network dependencies — all session data is
/// supplied by the caller via [NavigationSessionStartRequested].
/// This keeps the BLoC synchronous, deterministic, and trivially testable.
///
/// Future positioning updates will arrive via [NavigationPositionUpdated]
/// (introduced in a later sprint) and will not require structural changes here.
class NavigationSessionBloc
    extends Bloc<NavigationSessionEvent, NavigationSessionState> {
  NavigationSessionBloc() : super(const NavigationSessionIdle()) {
    on<NavigationSessionStartRequested>(_onStartRequested);
    on<NavigationSessionCancelRequested>(_onCancelRequested);
  }

  void _onStartRequested(
    NavigationSessionStartRequested event,
    Emitter<NavigationSessionState> emit,
  ) {
    final session = NavigationSession(
      origin: event.origin,
      destination: event.destination,
      route: event.route,
      floorName: event.floorName,
      startedAt: DateTime.now(),
    );
    emit(NavigationSessionActive(session: session));
  }

  void _onCancelRequested(
    NavigationSessionCancelRequested event,
    Emitter<NavigationSessionState> emit,
  ) {
    if (state is NavigationSessionIdle) return;
    emit(const NavigationSessionIdle());
  }
}
