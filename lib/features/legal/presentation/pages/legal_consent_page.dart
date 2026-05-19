import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_button.dart';
import '../../../../shared/widgets/lexi_ui/lexi_card.dart';
import '../../data/legal_consent_service.dart';

class LegalConsentPage extends ConsumerStatefulWidget {
  const LegalConsentPage({super.key});

  @override
  ConsumerState<LegalConsentPage> createState() => _LegalConsentPageState();
}

class _LegalConsentPageState extends ConsumerState<LegalConsentPage> {
  bool _isAccepting = false;

  @override
  Widget build(BuildContext context) {
    final consentService = ref.watch(legalConsentServiceProvider);
    final state = consentService.state;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: LexiColors.neutral50,
        body: SafeArea(
          child: state.isLoaded
              ? _buildConsentContent(context)
              : const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Widget _buildConsentContent(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(LexiSpacing.s16),
      children: [
        const SizedBox(height: LexiSpacing.s12),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LexiRadius.sm),
            child: Image.asset(
              'assets/images/logo_long.jpg',
              height: 52,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: LexiSpacing.s20),
        Text(
          'الموافقة على الشروط والخصوصية',
          style: LexiTypography.h2,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: LexiSpacing.s8),
        Text(
          'قبل استخدام التطبيق، نحتاج موافقتك على طريقة التعامل مع البيانات اللازمة لتشغيل المتجر وخدمة الطلبات.',
          style: LexiTypography.bodyMd.copyWith(
            color: LexiColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: LexiSpacing.s16),
        LexiCard(
          padding: const EdgeInsets.all(LexiSpacing.s16),
          boxShadow: LexiShadows.cardLow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _ConsentPoint(
                icon: FontAwesomeIcons.database,
                title: 'البيانات التي قد نجمعها',
                body:
                    'الاسم، رقم الهاتف، العنوان، المدينة، بيانات الطلبات، السلة، المفضلة، بيانات الدفع أو إثبات الدفع عند الحاجة، رمز إشعارات الجهاز، وبيانات تقنية وسجلات أخطاء لتحسين الاستقرار.',
              ),
              SizedBox(height: LexiSpacing.s12),
              _ConsentPoint(
                icon: FontAwesomeIcons.circleQuestion,
                title: 'سبب جمع البيانات',
                body:
                    'إنشاء الحساب، إتمام الطلبات، التوصيل، الدعم، الإشعارات المتعلقة بالطلبات، تحسين الأداء، منع الأخطاء، وتأمين الحساب.',
              ),
              SizedBox(height: LexiSpacing.s12),
              _ConsentPoint(
                icon: FontAwesomeIcons.lock,
                title: 'كلمة المرور والجلسة',
                body:
                    'كلمة المرور لا تُعرض داخل التطبيق، ويتم التعامل مع الجلسة عبر tokens آمنة.',
              ),
              SizedBox(height: LexiSpacing.s12),
              _ConsentPoint(
                icon: FontAwesomeIcons.locationDot,
                title: 'الموقع',
                body:
                    'لا نطلب الموقع إلا عندما تختار بنفسك استخدام موقعي لتعبئة العنوان.',
              ),
            ],
          ),
        ),
        const SizedBox(height: LexiSpacing.s16),
        LexiButton(
          label: 'أوافق وأتابع',
          isFullWidth: true,
          isLoading: _isAccepting,
          onPressed: _isAccepting ? null : _acceptAndContinue,
        ),
        const SizedBox(height: LexiSpacing.s8),
        Row(
          children: [
            Expanded(
              child: LexiButton(
                label: 'سياسة الخصوصية',
                type: LexiButtonType.text,
                onPressed: () => context.push(AppRoutePaths.privacyPolicy),
              ),
            ),
            Expanded(
              child: LexiButton(
                label: 'شروط الاستخدام',
                type: LexiButtonType.text,
                onPressed: () => context.push(AppRoutePaths.termsOfUse),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _acceptAndContinue() async {
    setState(() => _isAccepting = true);
    try {
      await ref.read(legalConsentServiceProvider).acceptCurrentVersion();
      if (!mounted) {
        return;
      }
      context.go(_safeNextPath(context) ?? AppRoutePaths.home);
    } finally {
      if (mounted) {
        setState(() => _isAccepting = false);
      }
    }
  }

  String? _safeNextPath(BuildContext context) {
    final rawNext = GoRouterState.of(context).uri.queryParameters['next'];
    if (rawNext == null || rawNext.trim().isEmpty) {
      return null;
    }

    final decoded = Uri.decodeFull(rawNext.trim());
    final parsed = Uri.tryParse(decoded) ?? Uri.tryParse(rawNext.trim());
    if (parsed == null || parsed.scheme.isNotEmpty || parsed.host.isNotEmpty) {
      return null;
    }

    if (!parsed.path.startsWith('/') ||
        parsed.path == AppRoutePaths.legalConsent ||
        parsed.path.startsWith('/legal')) {
      return null;
    }

    return parsed.hasQuery ? '${parsed.path}?${parsed.query}' : parsed.path;
  }
}

class _ConsentPoint extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _ConsentPoint({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: LexiColors.brandPrimary.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(LexiRadius.sm),
          ),
          child: Center(
            child: FaIcon(icon, size: 15, color: LexiColors.brandBlack),
          ),
        ),
        const SizedBox(width: LexiSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: LexiTypography.labelLg),
              const SizedBox(height: LexiSpacing.s4),
              Text(
                body,
                style: LexiTypography.bodySm.copyWith(
                  color: LexiColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
