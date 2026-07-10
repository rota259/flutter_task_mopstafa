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

  const SafetyState({
    this.contacts = const [],
    this.isSendingSos = false,
    this.notice,
    this.noticeIsError = false,
  });

  SafetyState copyWith({
    List<EmergencyContactModel>? contacts,
    bool? isSendingSos,
    String? notice,
    bool clearNotice = false,
    bool noticeIsError = false,
  }) {
    return SafetyState(
      contacts: contacts ?? this.contacts,
      isSendingSos: isSendingSos ?? this.isSendingSos,
      notice: clearNotice ? null : (notice ?? this.notice),
      noticeIsError: clearNotice ? false : noticeIsError,
    );
  }

  @override
  List<Object?> get props => [contacts, isSendingSos, notice, noticeIsError];
}
