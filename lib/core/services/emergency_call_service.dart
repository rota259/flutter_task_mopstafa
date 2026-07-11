import 'package:url_launcher/url_launcher.dart';

/// Single place that dials Egypt's 122 police emergency line via the `tel:`
/// scheme — shared by [SafetyCubit] (in-screen "Call 122" button) and the
/// slide-menu's "Call 122" entry (app_drawer.dart), which has no access to
/// SafetyCubit (only ever provided via BlocProvider at the /safety route).
/// Keeping this here means there is exactly one implementation of the dial
/// call, not two copies that could drift.
class EmergencyCallService {
  EmergencyCallService._();

  static const String emergencyNumber = '122';

  /// Dials 122 immediately — no confirmation dialog, this is the fast path.
  static Future<bool> call122() => _dial(emergencyNumber);

  static Future<bool> _dial(String phone) async {
    try {
      return await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (_) {
      return false;
    }
  }
}
