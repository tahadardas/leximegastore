أكيد يا طه. هذا برومبت تنفيذي احترافي ومخصص للكود، مبني على بنية مشروعك الحالية وعلى الصورة الأخيرة التي أعجبتك. انسخه كما هو إلى Cursor / Claude Code / Codex / أي AI Coding Agent.

أنت تعمل على مشروع Flutter + WordPress/WooCommerce باسم leximegastore لتطبيق عربي باسم Lexi Mega Store.

المطلوب تحويل تصميم كروت المنتجات والواجهة الرئيسية برمجياً ليطابق المرجع البصري المرفق قدر الإمكان، مع الحفاظ الكامل على هوية Lexi البصرية:
- الأصفر الأساسي Lexi.
- الأسود.
- الأبيض.
- الرماديات الناعمة.
- خط Cairo.
- RTL.
- عدم استخدام ألوان التطبيق المرجعي الأحمر/الأزرق كهوية أساسية.
- الأحمر يستخدم فقط للتنبيه/الخصم إذا لزم.

المرجع البصري الأساسي:
الكرت يجب أن يظهر كما في الصورة الأخيرة:
- صورة المنتج بالأعلى.
- تقييم عائم فوق صورة المنتج في الجهة اليمنى بأسلوب badge أنيق.
- وسم التصنيف/البراند أسفل الصورة أو على بداية منطقة التفاصيل.
- اسم المنتج واضح وغير مغطى، يظهر حتى سطرين.
- وصف/سطر ثانوي اختياري تحت الاسم.
- السعر داخل صندوق واضح فوق الأزرار.
- زر السلة أسفل الكرت بلون Lexi الأصفر.
- أزرار المشاركة/المقارنة أو التعليق والمفضلة بلون أبيض/رمادي.
- لا يوجد أي تداخل بين السعر والاسم والأزرار.
- الكرت يبدو production-ready وليس مجرد UI تجريبي.

مهم جداً:
لا تعيد بناء التطبيق من الصفر.
لا تحذف ProductCard الحالي.
لا تكسر callbacks الحالية.
لا تحذف brandName أو onBrandTap.
لا تكسر السلة أو المفضلة أو فتح المنتج أو فتح البراند أو المشاركة أو التعليقات.
لا تستخدم mock data.
لا تكسر WordPress/WooCommerce API.
نفّذ التعديلات داخل المكونات المركزية بحيث تنعكس على كل الصفحات.

---

# 1. الملفات الأساسية المطلوب تعديلها

ابدأ من هذه الملفات:

- lib/shared/widgets/product_card.dart
- lib/shared/widgets/product_card_image.dart
- lib/shared/widgets/product_card_skeleton.dart
- lib/shared/widgets/add_to_cart_button.dart

ثم راجع أماكن الاستخدام:

- lib/features/home/presentation/pages/home_page.dart
- lib/features/home/presentation/widgets/featured_products_carousel_widget.dart
- lib/features/product/presentation/pages/products_listing_page.dart
- lib/features/product/presentation/widgets/offers_masonry_grid.dart
- lib/features/categories/presentation/pages/category_products_page.dart
- lib/features/search/widgets/search_product_tile.dart

واستخدم Design System الحالي:

- lib/design_system/lexi_tokens.dart
- lib/design_system/lexi_typography.dart

لا تستخدم ألوان hardcoded إلا عند الضرورة القصوى. استخدم LexiColors و LexiTypography و LexiSpacing و LexiRadius.

---

# 2. الهدف الأساسي: إصلاح كرت المنتج

المشكلة الحالية:
اسم المنتج يتم تغطيته أو ضغطه بعد إضافة صندوق السعر والأزرار.
المطلوب:
إعادة بناء hierarchy داخل ProductCard بحيث لا يحدث أي overlap.

الترتيب الإجباري داخل الكرت:

1. Product image area.
2. Floating rating badge فوق الصورة من جهة اليمين.
3. Floating wishlist heart يمكن أن يبقى أعلى الصورة أو حسب التصميم.
4. Category/brand chip أسفل الصورة أو بداية منطقة التفاصيل.
5. Product title واضح.
6. Optional subtitle/description.
7. Price panel واضح.
8. Bottom action row.

ممنوع:
- ممنوع أن يغطي price panel اسم المنتج.
- ممنوع أن تغطي الأزرار السعر.
- ممنوع أن يكون السعر داخل نفس Row مع زر السلة.
- ممنوع إخفاء السعر في compact mode.
- ممنوع قطع السعر إلى "...".
- ممنوع حذف brand chip إذا brandName موجود.

---

# 3. أضف ProductCardDensity

أضف enum داخل product_card.dart أو ملف مناسب:

```dart
enum ProductCardDensity {
  comfortable,
  compact,
  mini,
}

أضف إلى ProductCard:

final ProductCardDensity density;

مع default:

this.density = ProductCardDensity.compact,

استخدم density للتحكم في:

ارتفاع الصورة.

عدد أسطر الاسم.

حجم الخط.

حجم الأزرار.

إظهار/إخفاء الوصف.

حجم price panel.

المسافات الداخلية.


القواعد:

comfortable:

صورة أكبر.

اسم المنتج سطرين.

وصف ظاهر عند توفره.

السعر واضح.

الأزرار كبيرة.


compact:

صورة متوسطة.

اسم المنتج سطرين.

وصف قصير أو مخفي إذا المساحة لا تكفي.

السعر واضح.

الأزرار متوسطة.


mini:

صورة أقصر.

اسم المنتج سطر أو سطرين حسب المساحة.

لا وصف.

السعر واضح.

الأزرار أصغر لكن قابلة للنقر.



لا تعتمد فقط على cardHeight لاكتشاف compact. استخدم density صريحاً، ويمكن دعم fallback من القياسات عند الحاجة.


---

4. تصميم الصورة والتقييم العائم

داخل Stack الخاص بصورة المنتج:

أضف RatingBadge عائم على الصورة من جهة اليمين، تقريباً في النصف السفلي من الصورة أو عند الحافة السفلية اليمنى.

الشكل المطلوب:

Container أبيض.

Radius كبير.

Shadow ناعم.

padding أفقي 8 وعمودي 5 تقريباً.

يحتوي على نجمة صفراء وقيمة التقييم.

يظهر فقط إذا rating > 0.

لا يغطي جزءاً مهماً من المنتج.

لا يدخل في منطقة اسم المنتج.


مثال تقريبي:

PositionedDirectional(
  end: 10,
  bottom: 10,
  child: _FloatingRatingBadge(
    rating: widget.rating,
  ),
)

لكن إذا الصورة فيها dots أو overlays أخرى، اضبط bottom لتجنب التداخل.

استخدم:

star color: LexiColors.brandPrimary أو LexiColors.warning.

text color: LexiColors.brandBlack.

background: LexiColors.white.

shadow: LexiShadows.cardLow.


لا تعرض rating row التقليدي أسفل الاسم إذا صار التقييم فوق الصورة. يمكن عرض reviewsCount فقط تحت الاسم بشكل خفيف، مثل: (10) أو أخفه إذا لا توجد مساحة.


---

5. تصميم اسم المنتج

اسم المنتج يجب أن يكون واضحاً وغير مغطى.

داخل details area:

استخدم Text maxLines = 2 في compact و comfortable.

في mini يمكن maxLines = 1 أو 2 حسب عرض البطاقة.

استخدم overflow ellipsis فقط بعد إعطاء مساحة كافية.

لا تضع Expanded بطريقة تجعل price panel يزحف فوق الاسم.

لا تجعل title داخل Stack.

لا تجعل price panel position absolute.


مقترح:

Text(
  widget.name,
  maxLines: density == ProductCardDensity.mini ? 2 : 2,
  overflow: TextOverflow.ellipsis,
  textAlign: TextAlign.right,
  style: LexiTypography.title.copyWith(
    fontSize: titleSize,
    fontWeight: FontWeight.w800,
    color: LexiColors.brandBlack,
    height: 1.25,
  ),
)

يجب أن يكون الاتجاه RTL ومحاذاة النص من اليمين.


---

6. Brand / Category Chip

لا تحذف العلامة التجارية.

إذا brandName موجود:

اعرض chip صغير.

عند الضغط نفذ onBrandTap.

استخدم لون خلفية خفيف من الأصفر أو neutral.

لا تترك chip يأكل مساحة كبيرة.


إذا brandName غير موجود:

يمكن عرض badgeText أو category label إن كان موجوداً.

إذا لا يوجد، لا تعرض شيئاً.


الشكل:

خلفية: LexiColors.brandPrimary.withOpacity خفيف أو لون أصفر فاتح.

text: LexiColors.brandBlack.

radius: LexiRadius.full.

padding صغير.



---

7. Price Panel

السعر يجب أن يظهر داخل صندوق واضح فوق الأزرار ومن ناحية اليمين.

أنشئ widget خاص داخل product_card.dart:

class _ProductPricePanel extends StatelessWidget {
  final String price;
  final String? oldPrice;
  final bool compact;

  const _ProductPricePanel({
    required this.price,
    this.oldPrice,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    ...
  }
}

المواصفات:

width: double.infinity.

background: LexiColors.neutral50 أو white.

border: LexiColors.neutral200.

radius: 12.

padding: 8.

محاذاة RTL إلى اليمين.

label صغير: "السعر".

price كبير وواضح.

oldPrice مشطوب إذا موجود.

السعر لا يظهر كـ ellipsis.

استخدم FittedBox أو Flexible بحذر حتى يبقى السعر مقروءاً.


مثال:

Container(
  width: double.infinity,
  padding: const EdgeInsetsDirectional.fromSTEB(10, 7, 10, 7),
  decoration: BoxDecoration(
    color: LexiColors.neutral50,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: LexiColors.neutral200),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        'السعر',
        style: LexiTypography.caption.copyWith(
          fontWeight: FontWeight.w700,
          color: LexiColors.neutral600,
        ),
      ),
      const SizedBox(height: 2),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (oldPrice != null && oldPrice!.trim().isNotEmpty) ...[
            Flexible(
              child: Text(
                oldPrice!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LexiTypography.caption.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: LexiColors.neutral500,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                price,
                maxLines: 1,
                style: LexiTypography.priceMd.copyWith(
                  color: LexiColors.brandBlack,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  ),
)

مهم: لا تضع السعر في نفس Row مع AddToCartButton. صندوق السعر يجب أن يكون قبل action row دائماً.


---

8. Bottom Action Row

أسفل price panel مباشرة أضف action row.

المطلوب:

زر السلة باللون الأصفر Lexi.

الأيقونة سوداء أو داكنة وواضحة.

بقية الأزرار بيضاء/neutral.

ارتفاع الأزرار 40-44 تقريباً.

لا تلتصق الأزرار بالسعر.

لا يوجد overflow.


ترتيب مقترح داخل RTL:

زر السلة في بداية الصف من اليمين أو حسب التصميم النهائي المتوازن.

زر مشاركة أو تعليق.

زر مفضلة أو compare إذا كان feature موجوداً.


بما أن التطبيق الحالي عنده:

onAddToCart

onShare

onComment

onWishlistToggle


استخدم هذه الوظائف الموجودة ولا تضف compare حقيقي بدون backend.

يمكن عرض:

cart

share

comment أو wishlist


لكن القلب العائم فوق الصورة موجود أيضاً، لذلك تجنب تكرار المفضلة بشكل مزعج. إذا أبقيت heart في الأسفل، تأكد أن تجربة المستخدم مفهومة.

زر السلة:

استخدم LexiColors.brandPrimary.

border radius 14.

icon color LexiColors.brandBlack.

shadow خفيف جداً.


إذا AddToCartButton الحالي لا يدعم backgroundColor، عدّله بشكل backward compatible بإضافة:

final Color? backgroundColor;
final Color? foregroundColor;
final Color? borderColor;

Default يحافظ على السلوك القديم. ثم مرر للزر:

backgroundColor: LexiColors.brandPrimary,
foregroundColor: LexiColors.brandBlack,


---

9. ضبط ارتفاع الكرت ومنع التداخل

لا تستخدم Stack في details area. لا تستخدم Positioned للسعر أو الأزرار داخل التفاصيل. استخدم Column منظم.

المشكلة الحالية غالباً أن المساحة لا تكفي، لذلك:

اضبط childAspectRatio في grids.

لا تحاول حشر التصميم داخل ارتفاع قديم.

إذا الكرت الجديد يحتاج ارتفاعاً أكبر، عدّل ratios.


داخل ProductCard: يمكن استخدام LayoutBuilder لحساب:

imageHeight

titleLines

actionButtonSize لكن بدون قص المحتوى.



---

10. تطبيق التصميم على HomePage

في home_page.dart:

استخدم ProductCard density compact للمنتجات العامة.

إذا هناك horizontal rails استخدم mini أو compact.

تأكد أن كل ProductCard يأخذ ارتفاع كافياً.

عدّل grid layout إذا كان ثابتاً.


إذا يوجد grid بـ:

SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  childAspectRatio: 0.51,
)

عدّله إلى LayoutBuilder/responsive metric.


---

11. تطبيق التصميم على ProductsListingPage

في products_listing_page.dart: استبدل grid الثابت بـ LayoutBuilder.

قواعد الأعمدة:

int resolveColumns(double width) {
  if (width >= 720) return 4;
  if (width >= 430) return 3;
  return 2;
}

اختر density:

final density = columns >= 3
    ? ProductCardDensity.mini
    : ProductCardDensity.compact;

اضبط childAspectRatio بعد تجربة واقعية:

2 columns: ابدأ بـ 0.50 إلى 0.56.

3 columns: ابدأ بـ 0.48 إلى 0.54.

4 columns: ابدأ بـ 0.46 إلى 0.52.


المعيار ليس الرقم، المعيار:

الاسم غير مغطى.

السعر ظاهر.

الأزرار ظاهرة.

لا overflow.



---

12. تطبيق التصميم على FeaturedProductsCarouselWidget

في featured_products_carousel_widget.dart:

مرر density: ProductCardDensity.compact.

اضبط height بحيث لا يقطع السعر أو الأزرار.

لا تترك carousel height القديم إذا لم يعد يناسب الكرت.



---

13. تطبيق التصميم على OffersMasonryGrid

في offers_masonry_grid.dart:

مرر density: ProductCardDensity.compact.

عدّل _cardHeightFor حتى يستوعب:

الصورة.

الاسم.

price panel.

action row.


لا تسمح للمasonry بقص الأجزاء السفلية.



---

14. ProductCardSkeleton

عدّل ProductCardSkeleton ليطابق الشكل الجديد:

image block.

rating chip skeleton فوق الصورة.

brand chip skeleton.

title lines.

price panel skeleton.

action buttons skeleton.



---

15. Home Interface مثل المرجع

بعد إصلاح الكرت، راجع الرئيسية لتصبح أقرب للمرجع:

header نظيف.

search واضح.

cards متوازنة.

مسافات جيدة بين الكروت.

bottom navigation لا يغطي آخر صف.

لا يوجد card مقصوص خلف navigation.

حافظ على Lexi identity.



---

16. اختبارات القبول البصرية

يجب اختبار الحالات التالية:

Product names

اسم قصير.

اسم عربي طويل.

اسم فيه أرقام إنجليزية.

اسم من سطرين.

اسم طويل جداً.


النتيجة:

الاسم لا يُغطى.

لا يدخل تحت price panel.

لا يدخل تحت action row.


Prices

195 ل.س

445 ل.س

1,750 ل.س

1,999,999 ل.س

منتج مع old price.

منتج بدون old price.


النتيجة:

السعر واضح.

السعر داخل price panel.

price panel فوق الأزرار.

لا ellipsis قدر الإمكان.


Ratings

rating = 0

rating = 4.8

reviewsCount = 0

reviewsCount > 0


النتيجة:

rating badge يظهر فوق الصورة من اليمين إذا rating > 0.

لا يغطي المنتج بشكل سيئ.

إذا rating = 0 لا تعرض badge فارغ.


Actions

canAddToCart = true.

canAddToCart = false.

cartQty = 0.

cartQty > 0.

wishlist active/inactive.


النتيجة:

زر السلة أصفر.

الأزرار تعمل.

لا overflow.



---

17. اختبارات الصفحات

اختبر:

الصفحة الرئيسية.

صفحة التصنيف.

صفحة البراند.

صفحة العروض.

نتائج البحث.

المفضلة إذا تستخدم ProductCard.

أي شاشة أخرى تستخدم ProductCard.


اختبر الوظائف:

فتح المنتج.

فتح البراند.

إضافة للسلة.

زيادة/نقصان الكمية.

المفضلة.

المشاركة.

التعليق/المراجعات.

pull to refresh.

infinite scroll.



---

18. ممنوعات

ممنوع:

حذف ProductCard واستبداله بمكون جديد غير متوافق.

حذف brandName أو onBrandTap.

حذف callbacks.

إخفاء السعر.

وضع السعر مع الأزرار بنفس Row.

استخدام absolute positioning للسعر.

استخدام mock data.

تغيير API.

كسر WooCommerce/WordPress integration.

استخدام ألوان التطبيق المرجعي كهوية.

ترك أي RenderFlex overflow.

ترك أي text overlap.



---

19. بعد التنفيذ

شغّل:

flutter analyze
flutter test

ثم قدّم تقريراً:

1. الملفات المعدلة.


2. كيف تم منع تغطية اسم المنتج.


3. كيف تم نقل التقييم فوق الصورة.


4. كيف صار زر السلة أصفر.


5. كيف تم الحفاظ على البراند.


6. كيف تم تطبيق الكرت في الرئيسية والتصنيفات والبراند والعروض.


7. نتائج flutter analyze.


8. نتائج flutter test.


9. صور قبل/بعد.



ملاحظة مهمة للمنفّذ: لا تحاول حل المشكلة بتصغير الخط فقط. الحل الصحيح هو **إعادة توزيع المساحة داخل الكرت**. الاسم يحتاج مساحة محجوزة، والسعر يحتاج panel مستقل، والأزرار تحتاج صفاً مستقلاً. غير ذلك سنعود لنفس المشكلة بعد أول منتج اسمه طويل.