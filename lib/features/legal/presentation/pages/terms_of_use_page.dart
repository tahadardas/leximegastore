import 'package:flutter/material.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../widgets/legal_section_card.dart';

class TermsOfUsePage extends StatelessWidget {
  const TermsOfUsePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexiColors.neutral50,
      appBar: const LexiAppBar(title: 'شروط الاستخدام'),
      body: ListView(
        padding: const EdgeInsets.all(LexiSpacing.s16),
        children: const [
          _IntroText(),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'استخدام التطبيق',
            paragraphs: [
              'يستخدم التطبيق لتصفح المنتجات، إنشاء الحساب، إدارة الطلبات، التواصل مع الدعم، واستلام تحديثات مرتبطة بالطلبات.',
              'يجب استخدام التطبيق بطريقة قانونية ودون محاولة تعطيل الخدمة أو إساءة استخدامها.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'الحسابات',
            paragraphs: [
              'يتحمل المستخدم مسؤولية صحة البيانات التي يقدمها، مثل الاسم ورقم الهاتف والعنوان، ومسؤولية الحفاظ على سرية بيانات الدخول.',
              'كلمة المرور لا تُعرض داخل التطبيق، ويتم التعامل مع الجلسة عبر tokens آمنة.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'الطلبات والأسعار والعروض',
            paragraphs: [
              'تعرض الأسعار والعروض بحسب البيانات المتاحة من المتجر. قد تكون بعض العروض محدودة بوقت أو كمية، وتظهر فقط عندما تكون فعالة.',
              'قد يتغير توفر المنتجات أو السعر قبل تأكيد الطلب النهائي بحسب مخزون المتجر وسياساته.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'الدفع والتوصيل',
            paragraphs: [
              'يعتمد الدفع والتوصيل على الطرق المتاحة داخل التطبيق وفي مناطق الخدمة. قد يطلب المتجر إثبات دفع عند اختيار طريقة دفع تتطلب ذلك.',
              'يجب إدخال عنوان ورقم هاتف صحيحين لتسهيل التواصل والتوصيل.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'الإلغاء والاسترجاع',
            paragraphs: [
              'تخضع طلبات الإلغاء أو الاسترجاع لسياسة المتجر وحالة الطلب وطبيعة المنتج. يمكن التواصل مع الدعم للاستفسار عن الطلبات الجارية.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'حدود المسؤولية',
            paragraphs: [
              'نبذل جهدًا للحفاظ على دقة البيانات واستقرار الخدمة، لكن قد تحدث أخطاء تقنية أو تغييرات في التوفر. لا يتحمل التطبيق مسؤولية أي استخدام مخالف أو بيانات غير صحيحة يدخلها المستخدم.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'التواصل',
            paragraphs: [
              'يمكن التواصل مع الدعم من داخل التطبيق لأي سؤال عن الطلبات، الحساب، الدفع، التوصيل، أو هذه الشروط.',
            ],
          ),
        ],
      ),
    );
  }
}

class _IntroText extends StatelessWidget {
  const _IntroText();

  @override
  Widget build(BuildContext context) {
    return Text(
      'باستخدامك التطبيق فإنك توافق على هذه الشروط المبسطة الخاصة بمتجر إلكتروني.',
      style: LexiTypography.bodyLg.copyWith(color: LexiColors.textSecondary),
    );
  }
}



