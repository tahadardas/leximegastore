import 'package:flutter/material.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../widgets/legal_section_card.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexiColors.neutral50,
      appBar: const LexiAppBar(title: 'سياسة الخصوصية'),
      body: ListView(
        padding: const EdgeInsets.all(LexiSpacing.s16),
        children: const [
          _IntroText(),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'البيانات التي نجمعها',
            paragraphs: [
              'قد نجمع الاسم، رقم الهاتف، العنوان، المدينة، بيانات الطلبات، السلة، المفضلة، بيانات الدفع أو إثبات الدفع عند الحاجة، رمز إشعارات الجهاز، وبيانات تقنية وسجلات أخطاء تساعدنا على تحسين الاستقرار.',
              'لا نطلب الموقع إلا عندما يضغط المستخدم على خيار استخدام موقعي لتعبئة العنوان.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'لماذا نجمع البيانات',
            paragraphs: [
              'نستخدم البيانات لإنشاء الحساب، إتمام الطلبات، تجهيز التوصيل، تقديم الدعم، إرسال إشعارات مرتبطة بالطلبات، تحسين الأداء، منع الأخطاء، وحماية الحساب.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'مشاركة البيانات',
            paragraphs: [
              'قد نشارك البيانات الضرورية فقط مع مزودي الخدمة مثل الدفع، التوصيل، الإشعارات، التحليلات، أو خدمات رصد الأخطاء، وذلك بقدر ما يلزم لتشغيل الطلب والخدمة.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'التخزين والحماية',
            paragraphs: [
              'نتعامل مع الجلسة عبر tokens آمنة، ولا نعرض كلمة المرور داخل التطبيق. نستخدم وسائل التخزين المتاحة في النظام لحماية بيانات الجلسة والبيانات الحساسة.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'مدة الاحتفاظ والحذف',
            paragraphs: [
              'نحتفظ بالبيانات للمدة اللازمة لتشغيل الحساب والطلبات والدعم والالتزامات القانونية. عند حذف الحساب، يتم حذف أو طلب حذف البيانات المرتبطة بالحساب حسب المتطلبات القانونية والطلبات الجارية.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'حقوق المستخدم',
            paragraphs: [
              'يمكن للمستخدم طلب تحديث بياناته، الاستفسار عن استخدامها، أو طلب حذف الحساب من داخل التطبيق عندما يكون ذلك مدعومًا من الخادم.',
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: 'التواصل مع المتجر',
            paragraphs: [
              'لأي استفسار عن الخصوصية أو البيانات، يمكن التواصل مع الدعم من داخل التطبيق أو عبر قنوات التواصل الرسمية للمتجر.',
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
      'نوضح هنا كيف يتعامل Lexi Mega Store مع بياناتك داخل التطبيق بطريقة مختصرة وواضحة.',
      style: LexiTypography.bodyLg.copyWith(color: LexiColors.textSecondary),
    );
  }
}



