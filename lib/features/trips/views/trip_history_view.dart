import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/shimmer_skeleton.dart';
import '../cubit/trips_cubit.dart';
import '../cubit/trips_state.dart';
import 'widgets/trip_history_card.dart';

class TripHistoryView extends StatefulWidget {
  const TripHistoryView({super.key});

  @override
  State<TripHistoryView> createState() => _TripHistoryViewState();
}

class _TripHistoryViewState extends State<TripHistoryView> {
  @override
  void initState() {
    super.initState();
    context.read<TripsCubit>().loadTrips();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Ride History', style: AppTextStyles.h2(context)),
        centerTitle: true,
      ),
      body: BlocBuilder<TripsCubit, TripsState>(
        builder: (context, state) {
          if (state is TripsLoading || state is TripsInitial) {
            return const SkeletonList(itemCount: 7);
          }
          if (state is TripsError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<TripsCubit>().loadTrips(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is TripsLoaded) {
            final trips = state.trips;
            if (trips.isEmpty) {
              return const EmptyState(
                icon: Icons.route_outlined,
                title: 'No trips yet',
                message:
                    'Your completed rides will show up here. Book your first '
                    'trip to get started!',
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<TripsCubit>().loadTrips(),
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  context.widthPct(16),
                  context.heightPct(16),
                  context.widthPct(16),
                  context.heightPct(80),
                ),
                itemCount: trips.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: context.heightPct(12)),
                      child: Text(
                        'Recent Trips',
                        style: AppTextStyles.h3(context)
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                  final trip = trips[index - 1];
                  return TripHistoryCard(
                    trip: trip,
                    onTap: () =>
                        context.push('/trip-details/${trip.id}', extra: trip),
                  );
                },
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
