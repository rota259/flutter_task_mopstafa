import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

class _FaqItem {
  final String question;
  final String answer;
  const _FaqItem(this.question, this.answer);
}

class _FaqCategory {
  final IconData icon;
  final String title;
  final List<_FaqItem> items;
  const _FaqCategory({
    required this.icon,
    required this.title,
    required this.items,
  });
}

// TODO: replace with real FAQ content (CMS/backend) once one exists.
const _faqCategories = <_FaqCategory>[
  _FaqCategory(
    icon: Icons.directions_car_outlined,
    title: 'Trip issues',
    items: [
      _FaqItem(
        'My driver went to the wrong pickup point',
        'You can message or call your driver from the trip tracking screen to guide them to your exact location.',
      ),
      _FaqItem(
        'I was charged for a trip I cancelled',
        'A cancellation fee may apply if the driver was already close to pickup. Check your trip receipt for the breakdown.',
      ),
      _FaqItem(
        'I left an item in the car',
        'Open Trip History, select the trip, and use "Contact driver" to arrange a return.',
      ),
    ],
  ),
  _FaqCategory(
    icon: Icons.payment_outlined,
    title: 'Payment issues',
    items: [
      _FaqItem(
        'A charge looks incorrect',
        'Fares are calculated from distance, time and demand. Review the fare breakdown on your trip receipt.',
      ),
      _FaqItem(
        'How do I add a payment method?',
        'Go to Wallet and tap "Add card" to link a new payment method.',
      ),
      _FaqItem(
        'My recharge did not appear in my wallet',
        'Recharges usually apply within a few minutes. Contact support if it is still missing after 30 minutes.',
      ),
    ],
  ),
  _FaqCategory(
    icon: Icons.person_outline,
    title: 'Account',
    items: [
      _FaqItem(
        'How do I change my phone number?',
        'Go to Profile > Edit Profile to update your phone number.',
      ),
      _FaqItem(
        'How do I delete my account?',
        'Go to Settings and select "Delete Account". This action is permanent.',
      ),
      _FaqItem(
        'I forgot my password',
        'Use "Forgot password" on the login screen to reset it via email.',
      ),
    ],
  ),
  _FaqCategory(
    icon: Icons.shield_outlined,
    title: 'Safety',
    items: [
      _FaqItem(
        'How does the SOS button work?',
        'Hold the SOS button on the Safety screen to share your live location with your trusted contacts.',
      ),
      _FaqItem(
        'How do I add a trusted contact?',
        'Open the Safety screen and tap "Add New" under Emergency Contacts.',
      ),
      _FaqItem(
        'Is my trip audio recording private?',
        'Recordings are stored securely and only reviewed if you submit a safety report.',
      ),
    ],
  ),
  _FaqCategory(
    icon: Icons.report_gmailerrorred_outlined,
    title: 'Report a problem',
    items: [
      _FaqItem(
        'How do I report an unsafe driver?',
        'Open the trip in your history and select "Report an issue" to describe what happened.',
      ),
      _FaqItem(
        'How do I report a bug in the app?',
        'Use "Email us" below and describe the issue with as much detail as possible.',
      ),
    ],
  ),
];

/// Static Help & Support screen (Uber-style): search, FAQ categories, and a
/// contact-us block. No backend yet — all FAQ/contact content is dummy data,
/// marked with TODOs so it's easy to swap for the real thing later.
class HelpSupportView extends StatefulWidget {
  const HelpSupportView({super.key});

  @override
  State<HelpSupportView> createState() => _HelpSupportViewState();
}

class _HelpSupportViewState extends State<HelpSupportView> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_FaqCategory> get _filteredCategories {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _faqCategories;
    return _faqCategories.where((c) {
      if (c.title.toLowerCase().contains(q)) return true;
      return c.items.any((i) => i.question.toLowerCase().contains(q));
    }).toList();
  }

  Future<void> _launch(Uri uri) async {
    try {
      final ok = await launchUrl(uri);
      if (!ok) throw Exception('launch returned false');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open that link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _filteredCategories;
    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        backgroundColor: AppColors.grey50,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Help & Support', style: AppTextStyles.h2(context)),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          context.widthPct(20),
          context.heightPct(8),
          context.widthPct(20),
          context.heightPct(40),
        ),
        children: [
          Text(
            'How can we help?',
            style: AppTextStyles.h1(context).copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: context.heightPct(4)),
          Text(
            'Search our FAQs or reach out to support directly.',
            style: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.textSecondary),
          ),
          SizedBox(height: context.heightPct(16)),

          // Search bar — same rounded-grey style as the home "where to?" field.
          Container(
            padding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(context.widthPct(12)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              style: AppTextStyles.bodyMedium(context),
              decoration: InputDecoration(
                border: InputBorder.none,
                icon: Icon(Icons.search, color: AppColors.textSecondary),
                hintText: 'How can we help?',
                hintStyle: AppTextStyles.bodyMedium(context)
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
          ),
          SizedBox(height: context.heightPct(24)),

          Text(
            'FAQ CATEGORIES',
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: context.heightPct(12)),

          if (categories.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: context.heightPct(24)),
              child: Text(
                'No results for "${_query.trim()}"',
                style: AppTextStyles.bodyMedium(context)
                    .copyWith(color: AppColors.textSecondary),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(context.widthPct(12)),
              ),
              // Kills the default ExpansionTile top/bottom hairlines so the
              // accordion reads as a single card, matching the rest of the app.
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: Column(
                  children: [
                    for (var i = 0; i < categories.length; i++) ...[
                      _FaqCategoryTile(category: categories[i]),
                      if (i != categories.length - 1)
                        Divider(
                          height: 1,
                          color: AppColors.grey100,
                          indent: context.widthPct(52),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          SizedBox(height: context.heightPct(28)),

          Text(
            'CONTACT US',
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: context.heightPct(12)),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(context.widthPct(12)),
            ),
            child: Column(
              children: [
                _ContactRow(
                  icon: Icons.call_outlined,
                  title: 'Call us',
                  // TODO: replace with the real support phone number.
                  subtitle: '+20 800 123 4567',
                  showDivider: true,
                  onTap: () => _launch(Uri(scheme: 'tel', path: '+208001234567')),
                ),
                _ContactRow(
                  icon: Icons.email_outlined,
                  title: 'Email us',
                  // TODO: replace with the real support email address.
                  subtitle: 'support@za2zo2a.app',
                  showDivider: false,
                  onTap: () =>
                      _launch(Uri(scheme: 'mailto', path: 'support@za2zo2a.app')),
                ),
              ],
            ),
          ),
          SizedBox(height: context.heightPct(16)),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(vertical: context.heightPct(16)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.widthPct(12)),
                ),
              ),
              // TODO: wire to a real live-chat backend once one exists.
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Live chat is coming soon.')),
              ),
              icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
              label: Text(
                'Chat with support',
                style: AppTextStyles.button(context)
                    .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqCategoryTile extends StatelessWidget {
  final _FaqCategory category;
  const _FaqCategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
      childrenPadding: EdgeInsets.only(bottom: context.heightPct(8)),
      leading: Container(
        padding: EdgeInsets.all(context.widthPct(8)),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(context.widthPct(8)),
        ),
        child: Icon(category.icon, color: AppColors.primary, size: context.widthPct(20)),
      ),
      title: Text(
        category.title,
        style: AppTextStyles.bodyLarge(context).copyWith(fontWeight: FontWeight.w600),
      ),
      children: [
        for (final item in category.items)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(20),
              vertical: context.heightPct(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.question,
                  style: AppTextStyles.bodyMedium(context)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: context.heightPct(4)),
                Text(
                  item.answer,
                  style: AppTextStyles.bodySmall(context)
                      .copyWith(color: AppColors.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Same icon/title/subtitle/chevron row style as profile_view.dart's info
/// rows, kept local here to avoid coupling this feature to profile/.
class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showDivider;
  final VoidCallback onTap;

  const _ContactRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.showDivider,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.widthPct(12)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(16),
              vertical: context.heightPct(14),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: context.widthPct(20)),
                SizedBox(width: context.widthPct(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodyLarge(context)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: context.heightPct(2)),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.grey400, size: context.widthPct(20)),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: AppColors.grey100, indent: context.widthPct(52)),
      ],
    );
  }
}
