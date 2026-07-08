// lib/features/settings/presentation/screens/terms_privacy_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_values.dart';
import '../../../../../core/constants/app_strings.dart';
import '../widgets/last_updated_label.dart';
import '../widgets/legal_section.dart';
import '../widgets/settings_app_bar.dart';
import '../widgets/terms_privacy_tab.dart';

class TermsPrivacyScreen extends StatefulWidget {
  const TermsPrivacyScreen({super.key});

  @override
  State<TermsPrivacyScreen> createState() => _TermsPrivacyScreenState();
}

class _TermsPrivacyScreenState extends State<TermsPrivacyScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            SettingsAppBar(
            title: AppStrings.stTermsPrivacy,
              onBack: () => context.pop(),
            ),
            const Divider(height: 1, color: AppColors.cardBorder),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppValues.horizontalPadding,
                AppValues.paddingMd,
                AppValues.horizontalPadding,
                0,
              ),
              child: Container(
                height: AppValues.tabBarHeight,
                padding: const EdgeInsets.all(AppValues.tabBarInnerPadding),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(AppValues.radiusMd),
                ),
                child: Row(
                  children: [
                    TermsPrivacyTab(
                    label: AppStrings.stTermsOfUse,
                      isSelected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                    TermsPrivacyTab(
                    label: AppStrings.stPrivacyPolicy,
                      isSelected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppValues.paddingMd),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppValues.horizontalPadding,
                  vertical: AppValues.paddingSm,
                ),
                child: _selectedTab == 0
                    ? _TermsContent()
                    : _PrivacyContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsContent extends StatelessWidget {
  const _TermsContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LastUpdatedLabel(AppStrings.stLastUpdatedDate),
        SizedBox(height: AppValues.paddingMd),
        LegalSection(
          title: AppStrings.stTerms1Title,
          body: AppStrings.stTerms1Body,
        ),
        LegalSection(
          title: AppStrings.stTerms2Title,
          body: AppStrings.stTerms2Body,
        ),
        LegalSection(
          title: AppStrings.stTerms3Title,
          body: AppStrings.stTerms3Body,
        ),
        LegalSection(
          title: AppStrings.stTerms4Title,
          body: AppStrings.stTerms4Body,
        ),
        LegalSection(
          title: AppStrings.stTerms5Title,
          body: AppStrings.stTerms5Body,
        ),
        LegalSection(
          title: AppStrings.stTerms6Title,
          body: AppStrings.stTerms6Body,
        ),
        LegalSection(
          title: AppStrings.stTerms7Title,
          body: AppStrings.stTerms7Body,
        ),
        LegalSection(
          title: AppStrings.stTerms8Title,
          body: AppStrings.stTerms8Body,
          isLast: true,
        ),
        SizedBox(height: AppValues.paddingXl),
      ],
    );
  }
}

class _PrivacyContent extends StatelessWidget {
  const _PrivacyContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LastUpdatedLabel(AppStrings.stLastUpdatedDate),
        SizedBox(height: AppValues.paddingMd),
        LegalSection(
          title: AppStrings.stPrivacy1Title,
          body: AppStrings.stPrivacy1Body,
        ),
        LegalSection(
          title: AppStrings.stPrivacy2Title,
          body: AppStrings.stPrivacy2Body,
        ),
        LegalSection(
          title: AppStrings.stPrivacy3Title,
          body: AppStrings.stPrivacy3Body,
        ),
        LegalSection(
          title: AppStrings.stPrivacy4Title,
          body: AppStrings.stPrivacy4Body,
        ),
        LegalSection(
          title: AppStrings.stPrivacy5Title,
          body: AppStrings.stPrivacy5Body,
        ),
        LegalSection(
          title: AppStrings.stPrivacy6Title,
          body: AppStrings.stPrivacy6Body,
        ),
        LegalSection(
          title: AppStrings.stPrivacy7Title,
          body: AppStrings.stPrivacy7Body,
        ),
        LegalSection(
          title: AppStrings.stPrivacy8Title,
          body: AppStrings.stPrivacy8Body,
        ),
        LegalSection(
          title: AppStrings.stPrivacy9Title,
          body: AppStrings.stPrivacy9Body,
          isLast: true,
        ),
        SizedBox(height: AppValues.paddingXl),
      ],
    );
  }
}