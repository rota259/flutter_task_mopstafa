import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/driver_safety_cubit.dart';
import '../cubit/driver_safety_state.dart';
import 'driver_safety_blocking_screen.dart';

/// Wraps the whole app (via `MaterialApp.builder`) and, when a chat-safety
/// selfie demand is active, overlays a non-dismissable full-screen barrier
/// ABOVE the Navigator. Because it sits above all routes, the driver cannot
/// navigate, pop, or background-button their way past it. Transparent (just
/// returns [child]) for riders and whenever there's no active demand.
class DriverSafetyGate extends StatelessWidget {
  final Widget child;

  const DriverSafetyGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverSafetyCubit, DriverSafetyState>(
      buildWhen: (a, b) =>
          a.isBlocking != b.isBlocking || a.phase != b.phase,
      builder: (context, state) {
        return Stack(
          children: [
            child,
            if (state.isBlocking)
              Positioned.fill(
                // Swallow the system back button while blocking.
                child: PopScope(
                  canPop: false,
                  child: const DriverSafetyBlockingScreen(),
                ),
              ),
          ],
        );
      },
    );
  }
}
