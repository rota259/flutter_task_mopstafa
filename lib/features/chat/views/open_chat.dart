import 'package:flutter/material.dart';

import '../../../core/services/session_manager.dart';
import '../../../core/services/trip_socket_service.dart';
import '../../../injection_container.dart';
import '../cubit/chat_cubit.dart';
import '../data/chat_repo.dart';
import 'chat_screen.dart';

/// Opens the in-trip chat for [tripId]. Shared by BOTH the rider and driver
/// entry points — each just passes the other party's name/photo. The cubit is
/// built from DI (repo + shared socket + session), so it uses whichever user
/// is currently authenticated in this single app.
Future<void> openTripChat(
  BuildContext context, {
  required String tripId,
  required String otherName,
  String? otherPhotoUrl,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChatView(
        otherName: otherName,
        otherPhotoUrl: otherPhotoUrl,
        create: (_) => ChatCubit(
          repo: sl<ChatRepo>(),
          socket: sl<TripSocketService>(),
          session: sl<SessionManager>(),
          tripId: tripId,
        ),
      ),
    ),
  );
}
