import 'package:flutter/material.dart';
import 'package:jamiat/src/data/feature_tours/feature_tour_model.dart';
import 'package:jamiat/src/data/feature_tours/main_tour_targets.dart';

/// First-visit tour copy for every Jamiat Connect module.
class JamiatFeatureTours {
  JamiatFeatureTours._();

  static const marketTabIndex = 2;

  /// Bottom navigation, shown once after the first sign-in. The Market tab is
  /// only there for Jamiat members.
  static FeatureTour shell(
    MainTourTargets targets, {
    required bool isJamiatMember,
  }) {
    const copy = [
      ('Home', 'Your contributions, active campaigns and the latest news.'),
      ('Donate', 'Browse campaigns and choose one to support.'),
      ('Market', 'Discover products and services from the marketplace.'),
      ('Profile', 'Your details, donation history, autopay and support.'),
    ];
    return FeatureTour(
      id: 'shell',
      steps: [
        for (var i = 0; i < copy.length; i++)
          if (isJamiatMember || i != marketTabIndex)
            FeatureTourStep(
              id: 'nav_$i',
              title: copy[i].$1,
              description: copy[i].$2,
              targetKey: targets.navItems[i],
              padding: const EdgeInsets.all(2),
            ),
      ],
    );
  }

  /// Tour for a bottom-nav tab.
  static FeatureTour? forTab(
    int index,
    MainTourTargets targets, {
    required bool isJamiatMember,
  }) {
    switch (index) {
      case 0:
        return FeatureTour(
          id: 'home',
          steps: [
            FeatureTourStep(
              id: 'home_bell',
              title: 'Notifications',
              description: 'Updates and announcements show up here.',
              targetKey: targets.homeBell,
            ),
            FeatureTourStep(
              id: 'home_contributions',
              title: 'My contributions',
              description:
                  'See how much you have donated and how many campaigns you supported.',
              targetKey: targets.homeContributions,
              gestureType: GestureType.none,
            ),
            if (isJamiatMember)
              FeatureTourStep(
                id: 'home_quick_access',
                title: 'Quick access',
                description:
                    'Swipe for Autopay, Welfare, Events, Market, News and Programs.',
                targetKey: targets.homeQuickAccess,
                padding: const EdgeInsets.symmetric(vertical: 8),
                gestureType: GestureType.swipe,
              ),
            FeatureTourStep(
              id: 'home_campaigns',
              title: 'Active campaigns',
              description: 'Swipe to see more. Tap a campaign for the details.',
              targetKey: targets.homeCampaigns,
              padding: const EdgeInsets.symmetric(vertical: 8),
              gestureType: GestureType.swipe,
            ),
          ],
        );
      case 1:
        return FeatureTour(
          id: 'donate',
          steps: [
            FeatureTourStep(
              id: 'donate_search',
              title: 'Find a campaign',
              description: 'Search campaigns by name or cause.',
              targetKey: targets.donateSearch,
            ),
            FeatureTourStep(
              id: 'donate_categories',
              title: 'Categories',
              description: 'Tap a category to see only those campaigns.',
              targetKey: targets.donateCategories,
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            FeatureTourStep(
              id: 'donate_menu',
              title: 'Saved and history',
              description:
                  'Open your saved campaigns and donation history from this menu.',
              targetKey: targets.donateMenu,
            ),
          ],
        );
      case marketTabIndex:
        return FeatureTour(
          id: 'market',
          steps: [
            FeatureTourStep(
              id: 'market_search',
              title: 'Find a product',
              description: 'Search for products and services here.',
              targetKey: targets.marketSearch,
            ),
            FeatureTourStep(
              id: 'market_menu',
              title: 'Enquiries and saved',
              description:
                  'Your enquiries and saved products are in this menu.',
              targetKey: targets.marketMenu,
              padding: EdgeInsets.zero,
            ),
          ],
        );
      case 3:
        return FeatureTour(
          id: 'profile',
          steps: [
            FeatureTourStep(
              id: 'profile_header',
              title: 'Your profile',
              description: 'Your photo, member ID and donation totals.',
              targetKey: targets.profileHeader,
              gestureType: GestureType.none,
            ),
            if (isJamiatMember)
              FeatureTourStep(
                id: 'profile_qr',
                title: 'Your QR code',
                description:
                    'This is your member QR code. Tap Share to send it.',
                targetKey: targets.profileQr,
                gestureType: GestureType.none,
              ),
            FeatureTourStep(
              id: 'profile_menu',
              title: 'Your activity',
              description:
                  'Donation history comes first, with your other options below it.',
              targetKey: targets.profileMenu,
            ),
          ],
        );
      default:
        return null;
    }
  }

  static const notifications = ModuleTour(
    id: 'notifications',
    title: 'Notifications',
    description: 'Catch up on updates and announcements in one place.',
  );

  static const campaignDetails = ModuleTour(
    id: 'campaign_details',
    title: 'Support this cause',
    description: "When you're ready to help, start from here.",
    gestureType: GestureType.tap,
  );

  static const generalCampaigns = ModuleTour(
    id: 'general_campaigns',
    title: 'General campaigns',
    description: 'Search the list and open a campaign to support it.',
  );

  static const endingSoon = ModuleTour(
    id: 'ending_soon',
    title: 'Ending soon',
    description: 'These campaigns close within 3 days.',
  );

  static const savedCampaigns = ModuleTour(
    id: 'saved_campaigns',
    title: 'Saved campaigns',
    description: 'Campaigns you bookmark are kept here.',
  );

  static const donationHistory = ModuleTour(
    id: 'donation_history',
    title: 'My donations',
    description:
        'Every donation you make is listed here. Use the download button to save a copy.',
  );

  static const autopay = ModuleTour(
    id: 'autopay',
    title: 'Autopay',
    description: 'Tap Set up to start a recurring donation.',
    gestureType: GestureType.tap,
  );

  static const autopaySetup = ModuleTour(
    id: 'autopay_setup',
    title: 'Set up autopay',
    description: 'Choose the cause you want to support regularly.',
  );

  static const autopayDetails = ModuleTour(
    id: 'autopay_details',
    title: 'Autopay details',
    description: 'Check the status, amount and dates of this autopay.',
  );

  static const events = ModuleTour(
    id: 'events',
    title: 'Events',
    description:
        'Search for events, open one to register and find your tickets here.',
  );

  static const eventDetails = ModuleTour(
    id: 'event_details',
    title: 'Register',
    description: 'Book your place at this event from here.',
    gestureType: GestureType.tap,
  );

  static const registeredEvents = ModuleTour(
    id: 'registered_events',
    title: 'My events',
    description: 'Events you registered for, both upcoming and past.',
  );

  static const savedEvents = ModuleTour(
    id: 'saved_events',
    title: 'Saved events',
    description: 'Events you bookmark are kept here.',
  );

  static const tickets = ModuleTour(
    id: 'tickets',
    title: 'My tickets',
    description: 'Your event tickets, both upcoming and past.',
  );

  static const ticket = ModuleTour(
    id: 'ticket',
    title: 'My ticket',
    description: 'Show this ticket at the event, or download a copy.',
  );

  static const ticketScan = ModuleTour(
    id: 'ticket_scan',
    title: 'Scan tickets',
    description: "Point the camera at the QR code on an attendee's ticket.",
  );

  static const welfare = ModuleTour(
    id: 'welfare',
    title: 'Welfare services',
    description: 'Search the services and open one to learn more.',
  );

  static const welfareDetails = ModuleTour(
    id: 'welfare_details',
    title: 'About this service',
    description: 'Read about the service and any campaigns that support it.',
  );

  static const news = ModuleTour(
    id: 'news',
    title: 'News and announcements',
    description: 'Search the news and tap a story to read it.',
  );

  static const newsDetails = ModuleTour(
    id: 'news_details',
    title: 'Read the story',
    description:
        'The full story is here. If there is more news, swipe sideways to see it.',
    gestureType: GestureType.swipe,
  );

  static const programs = ModuleTour(
    id: 'programs',
    title: 'Empowerment programs',
    description: 'Search the programs and open one to see how to apply.',
  );

  static const programDetails = ModuleTour(
    id: 'program_details',
    title: 'About this program',
    description: 'Read the details here. The apply button is at the bottom.',
  );

  static const appliedPrograms = ModuleTour(
    id: 'applied_programs',
    title: 'Your programs',
    description: 'Programs you applied for and the ones you saved.',
  );

  static const productDetails = ModuleTour(
    id: 'product_details',
    title: 'Enquire',
    description: 'Interested in this product? Send an enquiry from here.',
    gestureType: GestureType.tap,
  );

  static const savedProducts = ModuleTour(
    id: 'saved_products',
    title: 'Saved products',
    description: 'Products you save from the marketplace are kept here.',
  );

  static const enquiries = ModuleTour(
    id: 'enquiries',
    title: 'Enquiries',
    description: 'Products you enquired about. Tap one to open it again.',
  );

  static const help = ModuleTour(
    id: 'help',
    title: 'Help and support',
    description: 'Find the email and phone number to reach the team.',
  );
}
