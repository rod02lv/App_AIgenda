// lib/features/settings/presentation/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../config/localization/locale_cubit.dart';
import '../../../../../config/localization/locale_state.dart';
import '../../../../../config/routes/route_names.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/constants/app_values.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/widgets/primary_button.dart';
import '../widgets/settings_app_bar.dart';
import '../widgets/settings_appearance_toggle.dart';
import '../widgets/settings_badge.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';

// NOTE: `enum AppLanguage` used to be declared right here (and, separately,
// again inside language_bottom_sheet.dart). Both copies are replaced by the
// single canonical definition in config/localization/locale_state.dart,
// imported above. Language state now lives in LocaleCubit instead of a
// local field + manual SharedPreferences calls in this screen.

// ─────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLightMode        = true;
  bool _pushNotifications  = true;
  bool _emailNotifications = false;
  bool _smartReminders     = true;
  bool _aiTaskGeneration   = true;

  Future<void> _openLanguageSheet() async {
    final currentLanguage = context.read<LocaleCubit>().state.language;
    final result = await showModalBottomSheet<AppLanguage>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LanguageBottomSheet(current: currentLanguage),
    );
    if (result != null && result != currentLanguage) {
      await context.read<LocaleCubit>().changeLocale(result);
    }
  }

  Widget _buildSwitch(bool value, ValueChanged<bool> onChanged) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.white,
      activeTrackColor: AppColors.primary,
      inactiveThumbColor: AppColors.white,
      inactiveTrackColor: AppColors.cardBorder,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            SettingsAppBar(title: AppStrings.stSettings, onBack: () => context.pop()),
            const Divider(height: 1, color: AppColors.cardBorder),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppValues.horizontalPadding,
                  vertical: AppValues.paddingLg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── GENERAL ──────────────────────────────
                    SettingsSection(
                      label: AppStrings.stGeneral,
                      tiles: [
                        SettingsTile(
                          icon: AppIcons.language,
                          iconBgColor: const Color(0xFFE8F4FF),
                          iconColor: const Color(0xFF3B82F6),
                          title: AppStrings.stLanguage,
                          subtitle: context
                              .watch<LocaleCubit>()
                              .state
                              .language
                              .displayName,
                          onTap: _openLanguageSheet,
                        ),
                        SettingsTile(
                          icon: AppIcons.brightness,
                          iconBgColor: const Color(0xFFF0EBFF),
                          iconColor: AppColors.primary,
                          title: AppStrings.stAppearance,
                          showChevron: false,
                          trailing: AppearanceToggle(
                            isLight: _isLightMode,
                            onChanged: (v) => setState(() => _isLightMode = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.paddingXl),

                    // ── NOTIFICATIONS ─────────────────────────
                    SettingsSection(
                      label: AppStrings.stNotifications,
                      tiles: [
                        SettingsTile(
                          icon: AppIcons.notifications,
                          iconBgColor: const Color(0xFFFFF3E8),
                          iconColor: AppColors.ownerOrange,
                          title: AppStrings.stPushNotifications,
                          showChevron: false,
                          trailing: _buildSwitch(
                            _pushNotifications,
                            (v) => setState(() => _pushNotifications = v),
                          ),
                        ),
                        SettingsTile(
                          icon: AppIcons.email,
                          iconBgColor: const Color(0xFFFFF3E8),
                          iconColor: AppColors.ownerOrange,
                          title: AppStrings.stEmailNotifications,
                          showChevron: false,
                          trailing: _buildSwitch(
                            _emailNotifications,
                            (v) => setState(() => _emailNotifications = v),
                          ),
                        ),
                        SettingsTile(
                          icon: AppIcons.calendar,
                          iconBgColor: const Color(0xFFFFF3E8),
                          iconColor: AppColors.ownerOrange,
                          title: AppStrings.stSmartReminders,
                          showChevron: false,
                          trailing: _buildSwitch(
                            _smartReminders,
                            (v) => setState(() => _smartReminders = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.paddingXl),

                    // ── ACCOUNT & SECURITY ────────────────────
                    SettingsSection(
                      label: AppStrings.stAccountSecurity,
                      tiles: [
                        SettingsTile(
                          icon: AppIcons.lockFilled,
                          iconBgColor: const Color(0xFFF0EBFF),
                          iconColor: AppColors.primary,
                          title: AppStrings.stPasswordSecurity,
                          subtitle: 'Last updated 3 months ago',
                          onTap: () => context.push(RouteNames.passwordSecurity),
                        ),
                        SettingsTile(
                          icon: Icons.devices_rounded,
                          iconBgColor: const Color(0xFFF0EBFF),
                          iconColor: AppColors.primary,
                          title: AppStrings.stActiveDevices,
                          showChevron: false,
                          trailing: SettingsBadge(
                            label: AppStrings.stTwoActive,
                            isPrimary: true,
                          ),
                          onTap: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.paddingXl),

                    // ── AI PREFERENCES ────────────────────────
                    SettingsSection(
                      label: AppStrings.stAIPreferences,
                      cardColor: const Color(0xFFEDE8FA),
                      tiles: [
                        SettingsTile(
                          icon: Icons.auto_awesome_rounded,
                          iconBgColor: AppColors.primary.withOpacity(0.15),
                          iconColor: AppColors.primary,
                          title: AppStrings.stAITaskGeneration,
                          showChevron: false,
                          trailing: _buildSwitch(
                            _aiTaskGeneration,
                            (v) => setState(() => _aiTaskGeneration = v),
                          ),
                        ),
                        SettingsTile(
                          icon: Icons.psychology_rounded,
                          iconBgColor: AppColors.accentGreen.withOpacity(0.15),
                          iconColor: AppColors.accentGreen,
                          title: AppStrings.stDefaultAssistant,
                          showChevron: false,
                          onTap: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.paddingXl),

                    // ── SUPPORT ───────────────────────────────
                    SettingsSection(
                      label: '',
                      tiles: [
                        SettingsTile(
                          icon: Icons.help_outline_rounded,
                          iconBgColor: const Color(0xFFE8F4FF),
                          iconColor: const Color(0xFF3B82F6),
                          title: AppStrings.stHelpCenter,
                          onTap: () => context.push(RouteNames.helpCenter),
                        ),
                        SettingsTile(
                          icon: Icons.description_outlined,
                          iconBgColor: const Color(0xFFF0EBFF),
                          iconColor: AppColors.primary,
                          title: AppStrings.stTermsPrivacy,
                          onTap: () => context.push(RouteNames.termsPrivacy),
                        ),
                        SettingsTile(
                          icon: Icons.info_outline_rounded,
                          iconBgColor: const Color(0xFFFFF3E8),
                          iconColor: const Color(0xFFF97316),
                          title: AppStrings.stAboutAigenda,
                          onTap: () => context.push(RouteNames.about),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppValues.paddingXl),

                    // ── Footer ────────────────────────────────
                    Center(
                      child: Column(
                        children: [
                          Text(
                            AppStrings.stVersionLabel,
                            style: GoogleFonts.outfit(
                                fontSize: 12, color: AppColors.wsSubtext),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.stCopyright,
                            style: GoogleFonts.outfit(
                                fontSize: 12, color: AppColors.wsSubtext),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppValues.paddingLg),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Language Bottom Sheet
// ─────────────────────────────────────────────
class _LanguageBottomSheet extends StatefulWidget {
  final AppLanguage current;

  const _LanguageBottomSheet({required this.current});

  @override
  State<_LanguageBottomSheet> createState() => _LanguageBottomSheetState();
}

class _LanguageBottomSheetState extends State<_LanguageBottomSheet> {
  late AppLanguage _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.current;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppValues.radiusCard),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppValues.horizontalPadding,
        AppValues.paddingSm,
        AppValues.horizontalPadding,
        AppValues.paddingXl + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Handle bar ──
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppValues.paddingLg),
              decoration: BoxDecoration(
                color: AppColors.wsHandleBar,
                borderRadius: BorderRadius.circular(AppValues.pillRadius),
              ),
            ),
          ),

          // ── Header ──
          Row(
            children: [
              Text(AppStrings.stGlobeEmoji, style: TextStyle(fontSize: 24)),
              const SizedBox(width: AppValues.paddingSm),
              Text(
                'Language',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.wsHeading,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.stChoosePreferredLanguage,
            style: GoogleFonts.outfit(fontSize: 14, color: AppColors.wsSubtext),
          ),
          const SizedBox(height: AppValues.paddingXl),

          // ── Options ──
          ...AppLanguage.values.map(
            (lang) => _LanguageOption(
              language: lang,
              isSelected: _selected == lang,
              onTap: () => setState(() => _selected = lang),
            ),
          ),

          const SizedBox(height: AppValues.paddingXl),
          PrimaryButton(
            text: AppStrings.stApplyLanguage,
            onPressed: () => Navigator.of(context).pop(_selected),
          ),
          const SizedBox(height: AppValues.paddingSm),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Language Option Card
// ─────────────────────────────────────────────
class _LanguageOption extends StatelessWidget {
  final AppLanguage language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppValues.animFast,
        margin: const EdgeInsets.only(bottom: AppValues.paddingSm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppValues.paddingMd,
          vertical: AppValues.paddingMd,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.05)
              : AppColors.white,
          borderRadius: BorderRadius.circular(AppValues.radiusLg),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: language == AppLanguage.arabic
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    language.displayName,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.wsHeading,
                    ),
                    textDirection: language == AppLanguage.arabic
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    language.subtitle,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: language == AppLanguage.english
                          ? AppColors.primary
                          : AppColors.wsSubtext,
                    ),
                    textDirection: language == AppLanguage.arabic
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppValues.paddingSm),
            AnimatedContainer(
              duration: AppValues.animFast,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.cardBorder,
                  width: 1.8,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                      color: AppColors.white, size: 16)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
