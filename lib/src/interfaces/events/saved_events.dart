import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jamiat/src/data/apis/event_api.dart';
import 'package:jamiat/src/data/constants/color_constants.dart';
import 'package:jamiat/src/data/constants/style_constants.dart';
import 'package:jamiat/src/data/models/event_model.dart';
import 'package:jamiat/src/data/providers/event_provider.dart';
import 'package:jamiat/src/data/services/event_share_service.dart';
import 'package:jamiat/src/data/services/haptic_helper.dart';
import 'package:jamiat/src/data/services/navigation_services.dart';
import 'package:jamiat/src/interfaces/components/async_content.dart';
import 'package:jamiat/src/interfaces/events/event_card.dart';
import 'package:jamiat/src/data/feature_tours/feature_tour_launcher.dart';
import 'package:jamiat/src/data/feature_tours/jamiat_feature_tours.dart';

class SavedEventsScreen extends ConsumerStatefulWidget {
  const SavedEventsScreen({super.key});

  @override
  ConsumerState<SavedEventsScreen> createState() => _SavedEventsScreenState();
}

class _SavedEventsScreenState extends ConsumerState<SavedEventsScreen> {
  final Map<String, bool> _bookmarkOverrides = {};
  String? _bookmarkLoadingId;
  String? _shareLoadingId;

  bool _isBookmarked(EventModel event) {
    return _bookmarkOverrides[event.id] ?? event.isBookmarked;
  }

  Future<void> _toggleBookmark(EventModel event) async {
    if (_bookmarkLoadingId != null) return;
    final currentlyBookmarked = _isBookmarked(event);
    setState(() => _bookmarkLoadingId = event.id);
    try {
      final api = ref.read(eventApiProvider);
      final res = currentlyBookmarked
          ? await api.removeBookmark(event.id)
          : await api.bookmarkEvent(event.id);
      if (!mounted) return;
      if (!res.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.message ?? 'Bookmark failed')),
        );
        return;
      }
      setState(() => _bookmarkOverrides[event.id] = !currentlyBookmarked);
      ref.invalidate(savedEventsProvider);
      ref.invalidate(eventsListProvider);
      ref.invalidate(eventDetailProvider(event.id));
    } finally {
      if (mounted) setState(() => _bookmarkLoadingId = null);
    }
  }

  Future<void> _shareEvent(EventModel event) async {
    if (_shareLoadingId != null) return;
    setState(() => _shareLoadingId = event.id);
    try {
      HapticHelper.impact(HapticImpact.light);
      await ref.read(eventShareServiceProvider).shareEvent(
            context: context,
            eventId: event.id,
            title: event.title,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _shareLoadingId = null);
    }
  }

  Widget _headerCircleButton({
    required Widget child,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: kWhite,
          border: Border.all(color: kGrey, width: 1.25),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedAsync = ref.watch(savedEventsProvider);

    return Scaffold(
      backgroundColor: kWhite,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                kScreenPaddingH,
                8,
                kScreenPaddingH,
                16,
              ),
              child: Row(
                children: [
                  _headerCircleButton(
                    onTap: () {
                      HapticHelper.impact(HapticImpact.light);
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.arrow_back,
                      color: kTextColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FeatureTourSpot(
                    tour: JamiatFeatureTours.savedEvents,
                    child: Text('Saved', style: kSectionTitleSB),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AsyncContent(
                asyncValue: savedAsync,
                onRetry: () => ref.invalidate(savedEventsProvider),
                builder: (events) {
                  if (events.isEmpty) {
                    return Center(
                      child: Text('No saved events', style: kEmptyStateM),
                    );
                  }
                  return RefreshIndicator(
                    color: kPrimaryColor,
                    onRefresh: () async {
                      ref.invalidate(savedEventsProvider);
                      await ref.read(savedEventsProvider.future);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: kScreenPaddingH,
                      ),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        return EventListCard(
                          event: event,
                          isBookmarked: _isBookmarked(event),
                          isBookmarkLoading: _bookmarkLoadingId == event.id,
                          isShareLoading: _shareLoadingId == event.id,
                          onTap: () {
                            HapticHelper.impact(HapticImpact.light);
                            NavigationService().pushNamed(
                              'EventDetails',
                              arguments: {'eventId': event.id},
                            );
                          },
                          onBookmark: () {
                            HapticHelper.impact(HapticImpact.light);
                            _toggleBookmark(event);
                          },
                          onShare: () => _shareEvent(event),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
