import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:za2zo2a/core/network/dio_client.dart';
import 'package:za2zo2a/core/services/session_manager.dart';
import 'package:za2zo2a/l10n/app_localizations.dart';
import 'package:za2zo2a/features/safety/cubit/safety_cubit.dart';
import 'package:za2zo2a/features/safety/data/repos/emergency_contacts_repo.dart';
import 'package:za2zo2a/features/safety/data/repos/live_share_repo.dart';
import 'package:za2zo2a/features/safety/views/safety_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const permissionChannel =
      MethodChannel('flutter.baseflow.com/permissions/methods');

  Future<SafetyCubit> buildCubit() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return SafetyCubit(
      EmergencyContactsRepo(prefs, SessionManager()),
      LiveShareRepo(DioClient(SessionManager())),
    );
  }

  Future<void> pumpSafetyView(WidgetTester tester, SafetyCubit cubit) async {
    // Use a tall phone-sized surface so the scrollable safety content and the
    // bottom sheets lay out without overflowing the default 800x600 test view.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(value: cubit, child: const SafetyView()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  // The SOS card runs an infinite "breathing" animation, so pumpAndSettle
  // would never settle — every wait below is a fixed-duration pump instead.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('Add New shows chooser; manual entry saves a contact',
      (tester) async {
    final cubit = await buildCubit();
    await pumpSafetyView(tester, cubit);

    await tester.ensureVisible(find.text('Add New'));
    await settle(tester);
    await tester.tap(find.text('Add New'));
    await settle(tester);

    // Both entry points offered.
    expect(find.text('Choose from Contacts'), findsOneWidget);
    expect(find.text('Enter Manually'), findsOneWidget);

    await tester.tap(find.text('Enter Manually'));
    await settle(tester);

    // The original manual form.
    expect(find.text('Add trusted contact'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Test Person');
    await tester.enterText(find.byType(TextFormField).at(1), '01012345678');
    await tester.tap(find.text('Add contact'));
    await settle(tester);

    // Saved through the same EmergencyContactsRepo flow → appears in list.
    expect(find.text('Test Person'), findsOneWidget);

    // Let the "contact added" snackbar's auto-hide timer fire so the test
    // doesn't end with a pending Timer.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('picker path with denied permission shows message, no crash',
      (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        permissionChannel, (call) async {
      if (call.method == 'requestPermissions') {
        final requested = (call.arguments as List).cast<int>();
        // 0 = PermissionStatus.denied
        return {for (final p in requested) p: 0};
      }
      if (call.method == 'checkPermissionStatus') return 0;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionChannel, null));

    final cubit = await buildCubit();
    await pumpSafetyView(tester, cubit);

    await tester.ensureVisible(find.text('Add New'));
    await settle(tester);
    await tester.tap(find.text('Add New'));
    await settle(tester);

    await tester.tap(find.text('Choose from Contacts'));
    await settle(tester);

    // Graceful denial: message + settings shortcut, not a SecurityException.
    expect(
      find.text('Contacts permission is needed to pick from your contacts.'),
      findsOneWidget,
    );
    expect(find.text('Open Settings'), findsOneWidget);

    // Drain the snackbar's 6s auto-hide timer.
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 1));
  });
}
