import 'package:equatable/equatable.dart';

import '../data/models/emergency_contact_model.dart';

class SafetyState extends Equatable {
  /// Trusted contacts saved by the rider, loaded from local storage.
  final List<EmergencyContactModel> contacts;

  /// True while getting the live location / firing off WhatsApp intents, so
  /// the UI can disable the SOS button and show a spinner (no double-submit).
  final bool isSendingSos;

  /// One-off feedback for the last action (e.g. "SOS sent to 2 contacts",
  /// "Add a trusted contact first"). Cleared by the view after showing it.
  final String? notice;
  final bool noticeIsError;

  /// True while a live-share session is active — the periodic location-push
  /// timer is running and the "Stop Sharing" control should be shown.
  final bool isLiveSharing;

  /// True while the initial start/stop network call is in flight, so the
  /// button can show a spinner without racing the timer state above.
  final bool isLiveShareBusy;

  final String? liveShareToken;
  final String? liveShareUrl;

  const SafetyState({
    this.contacts = const [],
    this.isSendingSos = false,
    this.notice,
    this.noticeIsError = false,
    this.isLiveSharing = false,
    this.isLiveShareBusy = false,
    this.liveShareToken,
    this.liveShareUrl,
  });

  SafetyState copyWith({
    List<EmergencyContactModel>? contacts,
    bool? isSendingSos,
    String? notice,
    bool clearNotice = false,
    bool noticeIsError = false,
    bool? isLiveSharing,
    bool? isLiveShareBusy,
    String? liveShareToken,
    String? liveShareUrl,
    bool clearLiveShare = false,
  }) {
    return SafetyState(
      contacts: contacts ?? this.contacts,
      isSendingSos: isSendingSos ?? this.isSendingSos,
      notice: clearNotice ? null : (notice ?? this.notice),
      noticeIsError: clearNotice ? false : noticeIsError,
      isLiveSharing: isLiveSharing ?? this.isLiveSharing,
      isLiveShareBusy: isLiveShareBusy ?? this.isLiveShareBusy,
      liveShareToken:
          clearLiveShare ? null : (liveShareToken ?? this.liveShareToken),
      liveShareUrl: clearLiveShare ? null : (liveShareUrl ?? this.liveShareUrl),
    );
  }

  @override
  List<Object?> get props => [
        contacts,
        isSendingSos,
        notice,
        noticeIsError,
        isLiveSharing,
        isLiveShareBusy,
        liveShareToken,
        liveShareUrl,
      ];
}
