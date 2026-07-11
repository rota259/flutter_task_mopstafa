import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_error.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/emergency_call_service.dart';
import '../data/models/emergency_contact_model.dart';
import '../data/repos/emergency_contacts_repo.dart';
import '../data/repos/live_share_repo.dart';
import 'safety_state.dart';

/// Drives the Safety & Emergency screen: manages trusted contacts (persisted
/// locally via [EmergencyContactsRepo]) and fires the emergency actions —
/// SOS (share the current location over WhatsApp with every trusted contact),
/// a friendlier "share my trip" broadcast, and a direct call to the 122
/// emergency line.
///
/// Everything here is client-side only: no backend call, no data leaves the
/// device except the WhatsApp message / phone call the OS dialer/WhatsApp
/// itself sends once launched.
class SafetyCubit extends Cubit<SafetyState> {
  final EmergencyContactsRepo _repo;
  final LiveShareRepo _liveShareRepo;

  static const String emergencyNumber = EmergencyCallService.emergencyNumber;

  /// How often the rider's coordinates are pushed while live-sharing.
  static const Duration _liveShareInterval = Duration(seconds: 12);

  Timer? _liveShareTimer;

  SafetyCubit(this._repo, this._liveShareRepo) : super(const SafetyState());

  @override
  Future<void> close() {
    // "Leaves the screen" per the spec — the timer must not keep pushing
    // location updates (or leak) once the safety screen (and its
    // BlocProvider) is gone. Best-effort stop; if it fails the backend's
    // own TTL still expires the session within a few hours.
    _liveShareTimer?.cancel();
    if (state.liveShareToken != null) {
      unawaited(_liveShareRepo.stop(state.liveShareToken!));
    }
    return super.close();
  }

  void loadContacts() {
    emit(state.copyWith(contacts: _repo.getAll(), clearNotice: true));
  }

  Future<void> addContact({
    required String name,
    required String phone,
    String relation = 'Trusted contact',
  }) async {
    final updated =
        await _repo.add(name: name, phone: phone, relation: relation);
    emit(state.copyWith(
      contacts: updated,
      notice: '$name was added to your trusted contacts',
    ));
  }

  Future<void> updateContact(EmergencyContactModel contact) async {
    final updated = await _repo.update(contact);
    emit(state.copyWith(contacts: updated, notice: 'Contact updated'));
  }

  Future<void> deleteContact(EmergencyContactModel contact) async {
    final updated = await _repo.delete(contact.id);
    emit(state.copyWith(
      contacts: updated,
      notice: '${contact.name} was removed',
    ));
  }

  void dismissNotice() => emit(state.copyWith(clearNotice: true));

  /// Dials 122 immediately — no confirmation dialog, this is the fast path.
  /// Delegates to [EmergencyCallService] so the slide-menu's "Call 122" entry
  /// (which has no access to this cubit) shares the exact same dial call.
  Future<bool> call122() => EmergencyCallService.call122();

  Future<bool> callContact(EmergencyContactModel contact) =>
      _dial(contact.phone);

  Future<bool> _dial(String phone) async {
    try {
      return await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (_) {
      return false;
    }
  }

  /// Best-effort current-location Google Maps link.
  ///
  /// Note on "live" location: WhatsApp does not expose a public way for a
  /// third-party app to start its continuous "Share Live Location" feature
  /// from a link — that only starts from inside WhatsApp's own UI. What we
  /// *can* do reliably from here is drop the exact current coordinates as a
  /// Google Maps link into the message, which is what this does. The contact
  /// gets your precise location the moment the button is pressed.
  Future<String?> _currentLocationLink() async {
    try {
      final position = await LocationService.getCurrentLocation();
      return 'https://www.google.com/maps/search/?api=1&query='
          '${position.latitude},${position.longitude}';
    } catch (_) {
      return null;
    }
  }

  /// SOS: grabs the current GPS fix and opens a prefilled WhatsApp chat for
  /// every trusted contact in turn, one after another.
  Future<void> sendSos() async {
    if (state.contacts.isEmpty) {
      emit(state.copyWith(
        notice: 'Add at least one trusted contact first',
        noticeIsError: true,
      ));
      return;
    }
    final mapsLink = await _broadcastPrologue();

    final message = StringBuffer()
      ..writeln('🚨 EMERGENCY — I need help right now.')
      ..writeln();
    if (mapsLink != null) {
      message
        ..writeln('My current location:')
        ..writeln(mapsLink)
        ..writeln();
    }
    message.write(
      'Please call me now or contact the authorities. '
      'Sent automatically from Za2zo2a Safety.',
    );

    await _broadcast(message.toString());
  }

  Future<String?> _broadcastPrologue() async {
    emit(state.copyWith(isSendingSos: true, clearNotice: true));
    return _currentLocationLink();
  }

  Future<void> _broadcast(String message) async {
    var sent = 0;
    final total = state.contacts.length;
    for (final contact in state.contacts) {
      final opened = await _openWhatsApp(contact.phone, message);
      if (opened) sent++;
      // Small gap so the OS doesn't drop back-to-back external-app launches.
      await Future.delayed(const Duration(milliseconds: 700));
    }

    emit(state.copyWith(
      isSendingSos: false,
      notice: sent == 0
          ? 'Could not open WhatsApp. Is it installed?'
          : sent == total
              ? 'Location sent to $sent contact${sent == 1 ? '' : 's'} on WhatsApp'
              : 'Sent to $sent of $total contacts — check WhatsApp',
      noticeIsError: sent == 0,
    ));
  }

  /// Share the location message with a single contact (per-contact WhatsApp
  /// shortcut in the list, outside of a full broadcast).
  Future<bool> shareLocationWith(EmergencyContactModel contact) async {
    final mapsLink = await _currentLocationLink();
    final message = mapsLink == null
        ? "Hi, I wanted to share my status with you — I couldn't fetch my location right now."
        : 'Hi, here is my current location:\n$mapsLink';
    return _openWhatsApp(contact.phone, message);
  }

  Future<bool> _openWhatsApp(String phone, String message) async {
    final uri = Uri.parse(
      'https://wa.me/${_toInternational(phone)}'
      '?text=${Uri.encodeComponent(message)}',
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// WhatsApp's wa.me links need the full international number (country code,
  /// no leading 0, no '+', no spaces/dashes). Contacts are typically entered
  /// in local Egyptian format (010/011/012/015 + 8 digits, per
  /// [Validators.phone]), so normalize those to +20 before building the link.
  String _toInternational(String phone) {
    var digits = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.startsWith('+')) digits = digits.substring(1);
    if (digits.startsWith('0')) {
      digits = '20${digits.substring(1)}';
    } else if (!digits.startsWith('20') && digits.length == 10) {
      digits = '20$digits';
    }
    return digits;
  }

  // ── Live location sharing ────────────────────────────────────────────

  /// Starts a live-share session: creates the backend session, begins
  /// pushing GPS fixes on [_liveShareInterval], and opens the OS share sheet
  /// (WhatsApp/SMS/etc — the rider picks who to send it to and taps send
  /// themselves) with the tracking link.
  Future<void> startLiveShare() async {
    if (state.isLiveSharing || state.isLiveShareBusy) return;
    emit(state.copyWith(isLiveShareBusy: true, clearNotice: true));
    try {
      final result = await _liveShareRepo.start();
      emit(state.copyWith(
        isLiveSharing: true,
        isLiveShareBusy: false,
        liveShareToken: result.token,
        liveShareUrl: result.shareUrl,
      ));
      _liveShareTimer?.cancel();
      _liveShareTimer =
          Timer.periodic(_liveShareInterval, (_) => _pushLiveLocation());
      unawaited(_pushLiveLocation()); // first fix immediately, don't wait a full interval
      await _shareLiveLink(result.shareUrl);
    } on ApiError catch (e) {
      emit(state.copyWith(
        isLiveShareBusy: false,
        notice: e.message,
        noticeIsError: true,
      ));
    }
  }

  Future<void> _pushLiveLocation() async {
    final token = state.liveShareToken;
    if (token == null) return;
    try {
      final position = await LocationService.getCurrentLocation();
      await _liveShareRepo.updateLocation(
        token: token,
        lat: position.latitude,
        lng: position.longitude,
      );
    } catch (_) {
      // Best-effort — a missed tick isn't fatal, the next timer fire retries.
    }
  }

  Future<void> _shareLiveLink(String url) async {
    final text =
        "Hi, I'm sharing my live location with you:\n$url\n\nSent from Za2zo2a Safety.";
    try {
      await Share.share(text, subject: 'My live location — Za2zo2a');
    } catch (_) {
      // The share sheet failing to open shouldn't tear down the session —
      // the rider can still copy the link themselves.
    }
  }

  /// Ends live sharing — stops the timer and invalidates the token
  /// server-side so the tracking page shows "no longer active".
  Future<void> stopLiveShare() async {
    final token = state.liveShareToken;
    if (token == null) return;
    _liveShareTimer?.cancel();
    _liveShareTimer = null;
    emit(state.copyWith(isLiveShareBusy: true));
    try {
      await _liveShareRepo.stop(token);
    } on ApiError catch (_) {
      // Fall through — local state is torn down regardless; the backend's
      // TTL expires the session on its own even if this call failed.
    }
    emit(state.copyWith(
      isLiveSharing: false,
      isLiveShareBusy: false,
      clearLiveShare: true,
      notice: 'Live sharing stopped',
    ));
  }
}
