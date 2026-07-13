import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/notifications_repo.dart';
import 'notifications_state.dart';

/// App-wide singleton so the home bell badge and the notifications screen
/// share the same unread count without a redundant fetch.
class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepo _repo;

  NotificationsCubit(this._repo) : super(const NotificationsInitial());

  Future<void> load() async {
    final current = state;
    if (current is! NotificationsLoaded) emit(const NotificationsLoading());
    try {
      final page = await _repo.getNotifications();
      emit(NotificationsLoaded(
        notifications: page.notifications,
        unreadCount: page.unreadCount,
      ));
    } catch (e) {
      // Keep whatever we already had (e.g. the bell badge) on a transient
      // failure instead of blanking it; only surface an error if we never
      // loaded anything yet.
      if (current is! NotificationsLoaded) {
        emit(NotificationsError('Could not load notifications: $e'));
      }
    }
  }

  /// Called when the rider opens the notifications screen — clears the bell
  /// badge immediately and tells the backend, so it stays cleared on refresh.
  Future<void> markAllAsRead() async {
    final current = state;
    if (current is! NotificationsLoaded || current.unreadCount == 0) return;
    emit(NotificationsLoaded(
      notifications:
          current.notifications.map((n) => n.copyWith(isRead: true)).toList(),
      unreadCount: 0,
    ));
    try {
      await _repo.markAllRead();
    } catch (_) {
      // Best-effort — badge stays cleared locally even if the call fails;
      // the next load() will reconcile with the server's real count.
    }
  }
}
