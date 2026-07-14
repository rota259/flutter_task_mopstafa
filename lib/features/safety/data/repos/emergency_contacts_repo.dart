import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/session_manager.dart';
import '../models/emergency_contact_model.dart';

/// Persists the rider's trusted emergency contacts on-device (SharedPreferences)
/// as a JSON-encoded list. Purely local — these numbers are only ever used to
/// open a prefilled WhatsApp/dialer intent from this device, they are never
/// transmitted to our backend.
///
/// The storage key is namespaced by the current user id so trusted contacts
/// never bleed across different accounts sharing the same device.
class EmergencyContactsRepo {
  static const _kContactsBase = 'safety_emergency_contacts';

  final SharedPreferences _prefs;
  final SessionManager _session;

  EmergencyContactsRepo(this._prefs, this._session);

  String get _kContacts =>
      '${_kContactsBase}_${_session.currentUserId ?? 'anon'}';

  List<EmergencyContactModel> getAll() {
    final raw = _prefs.getString(_kContacts);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) => EmergencyContactModel.fromJson(
                Map<String, dynamic>.from(m),
              ))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveAll(List<EmergencyContactModel> contacts) async {
    final raw = jsonEncode(contacts.map((c) => c.toJson()).toList());
    await _prefs.setString(_kContacts, raw);
  }

  Future<List<EmergencyContactModel>> add({
    required String name,
    required String phone,
    String relation = 'Trusted contact',
  }) async {
    final contacts = getAll();
    final contact = EmergencyContactModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      phone: phone.trim(),
      relation: relation.trim().isEmpty ? 'Trusted contact' : relation.trim(),
    );
    final updated = [...contacts, contact];
    await _saveAll(updated);
    return updated;
  }

  Future<List<EmergencyContactModel>> update(
    EmergencyContactModel contact,
  ) async {
    final contacts = getAll();
    final updated = [
      for (final c in contacts)
        if (c.id == contact.id) contact else c,
    ];
    await _saveAll(updated);
    return updated;
  }

  Future<List<EmergencyContactModel>> delete(String id) async {
    final contacts = getAll()..removeWhere((c) => c.id == id);
    await _saveAll(contacts);
    return contacts;
  }
}
