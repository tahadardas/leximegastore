// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ليكسي ميغا ستور';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get homeCategoriesTooltip => 'الأقسام';

  @override
  String get homeErrorTitle => 'تعذر تحميل الصفحة الرئيسية. حاول مرة أخرى.';

  @override
  String get homeEmptyStateTitle => 'لا توجد أقسام نشطة حالياً';

  @override
  String get homeHeaderTitle => 'اكتشف ترتيب المنتجات المختارة بعناية في كل قسم';

  @override
  String get actionViewAll => 'عرض الكل';

  @override
  String get actionAdd => 'إضافة';

  @override
  String get actionShare => 'مشاركة';

  @override
  String productAddedToCart(String productName) {
    return 'تمت إضافة $productName إلى السلة';
  }

  @override
  String get currencySymbol => 'ل.س';

  @override
  String get appProfileTitle => 'حسابي';

  @override
  String get appWishlistTitle => 'المتجر المفضل';

  @override
  String get appPaymentTitle => 'الدفع';

  @override
  String get appCheckoutTitle => 'إتمام الطلب';

  @override
  String get appMyOrdersTitle => 'طلباتي';

  @override
  String get loginWelcomeTitle => 'مرحباً بك في Lexi Mega Store';

  @override
  String get loginSubtitle => 'سجل الدخول للمتابعة';

  @override
  String get loginBiometric => 'الدخول بالبصمة';

  @override
  String get loginWithPasswordOption => 'أو سجل الدخول بكلمة المرور';

  @override
  String get loginEmailOrUsername => 'البريد أو اسم المستخدم أو رقم الهاتف';

  @override
  String get loginPassword => 'كلمة المرور';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get loginForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginCreateAccount => 'إنشاء حساب جديد';

  @override
  String get loginContinueAsGuest => 'متابعة كضيف';

  @override
  String get loginSuccess => 'تم تسجيل الدخول بنجاح';

  @override
  String get loginPasswordFirst => 'يرجى تسجيل الدخول بكلمة المرور أولاً.';

  @override
  String get loginBiometricUnavailable => 'البصمة غير متاحة على هذا الجهاز.';

  @override
  String get loginBiometricFailed => 'تعذر التحقق بالبصمة. حاول مرة أخرى.';

  @override
  String get loginSessionExpired => 'انتهت صلاحية الجلسة. يرجى تسجيل الدخول بكلمة المرور.';

  @override
  String get loginFailedGeneric => 'تعذر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get registerAppBarTitle => 'إنشاء حساب جديد';

  @override
  String get registerSectionTitle => 'بيانات التسجيل';

  @override
  String get registerCreateAccount => 'إنشاء الحساب';

  @override
  String get registerHaveAccount => 'لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String registerWelcomeMessage(Object name) {
    return 'مرحباً $name، تم إنشاء الحساب بنجاح.';
  }

  @override
  String get registerUseCurrentLocation => 'استخدام موقعي الحالي';

  @override
  String get registerAddressAutoFilled => 'تم تعبئة العنوان من موقعك الحالي.';

  @override
  String get registerAddressFetchFailed => 'تعذر جلب العنوان من الموقع.';

  @override
  String get registerFailedGeneric => 'تعذر إنشاء الحساب. حاول مرة أخرى.';

  @override
  String get checkoutPrev => 'السابق';

  @override
  String get checkoutNext => 'التالي';

  @override
  String get checkoutConfirmOrder => 'تأكيد الطلب';

  @override
  String get checkoutLoadCartFailed => 'تعذر تحميل السلة.';

  @override
  String get checkoutCartEmpty => 'السلة فارغة. أضف منتجات أولاً.';

  @override
  String get checkoutGoToCart => 'الذهاب للسلة';

  @override
  String get checkoutLeaveTitle => 'مغادرة صفحة إتمام الطلب؟';

  @override
  String get checkoutLeaveBody => 'لديك بيانات غير محفوظة. هل تريد العودة إلى السلة؟';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get checkoutLeaveAction => 'مغادرة';

  @override
  String get ordersLoadFailed => 'تعذر تحميل الطلبات حالياً. حاول مرة أخرى.';

  @override
  String get ordersEmptyTitle => 'لا توجد طلبات بعد';

  @override
  String get ordersEmptyDesc => 'عند إتمام أول طلب سيظهر هنا مع الحالة والتفاصيل.';

  @override
  String get ordersStartShopping => 'ابدأ التسوق';

  @override
  String ordersNumberPrefix(Object number) {
    return 'طلب #$number';
  }

  @override
  String ordersTotalLabel(Object total) {
    return 'الإجمالي: $total';
  }

  @override
  String ordersItemsCountLabel(Object count) {
    return 'عدد المنتجات: $count';
  }

  @override
  String get wishlistLoadFailed => 'تعذر تحميل المفضلة';

  @override
  String get wishlistEmptyTitle => 'قائمة المفضلة فارغة';

  @override
  String get wishlistBrowseProducts => 'تصفح المنتجات';

  @override
  String get profileActionsTitle => 'إجراءات الحساب';

  @override
  String get profileSettingsTitle => 'الإعدادات';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageChoose => 'اختر لغة التطبيق';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileSupportTooltip => 'الدعم';

  @override
  String get homeCategoriesTitle => 'التصنيفات';

  @override
  String get homeCategoriesLoadFailed => 'تعذر تحميل التصنيفات حالياً.';

  @override
  String get homeNoProductsNow => 'لا توجد منتجات حالياً.';

  @override
  String get homeNoActiveCategories => 'لا توجد فئات نشطة حالياً.';

  @override
  String get homeSearchHint => 'ابحث عن المنتجات...';

  @override
  String get paymentInfoIntro => 'اختيار وسيلة الدفع يتم أثناء إتمام الطلب.';

  @override
  String get paymentInfoSteps => 'عد إلى السلة ثم اضغط \"إتمام الطلب\" للمتابعة.';

  @override
  String get paymentGoToCart => 'الذهاب إلى السلة';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonYes => 'نعم';

  @override
  String get commonNo => 'لا';

  @override
  String get exitConfirmTitle => 'تأكيد الخروج';

  @override
  String get exitConfirmBody => 'هل تريد الخروج من التطبيق؟';

  @override
  String get navDeals => 'العروض';

  @override
  String get navCart => 'السلة';

  @override
  String get drawerIncompletePayments => 'شام كاش غير المكتملة';

  @override
  String get drawerTrackOrder => 'تتبع طلب';

  @override
  String get drawerLogin => 'تسجيل الدخول';

  @override
  String get drawerLegal => 'شروط الاستخدام وسياسة الخصوصية';

  @override
  String get drawerAdminDashboard => 'لوحة التحكم';

  @override
  String get drawerAdminAccess => 'صلاحية مدير';

  @override
  String get drawerCourierDashboard => 'لوحة تحكم المندوب';

  @override
  String get drawerCourierSubtitle => 'طلبات التوصيل والحالة';

  @override
  String get drawerLogout => 'تسجيل الخروج';

  @override
  String get drawerGuestWelcome => 'أهلًا بك زائرنا الكريم';

  @override
  String drawerUserWelcome(Object name) {
    return 'مرحبًا، $name';
  }

  @override
  String get categoriesIntro => 'تصفّح الأقسام الرئيسية ثم افتح الأقسام الفرعية من السهم.';

  @override
  String get categoriesMain => 'الأقسام الرئيسية';

  @override
  String get categoriesNoChildren => 'لا توجد أقسام فرعية متاحة حالياً.';

  @override
  String get categoriesEmpty => 'لا توجد أقسام متاحة حالياً';

  @override
  String get homeFeaturedProducts => 'منتجات مميزة';

  @override
  String get homeSuggestedProducts => 'منتجات مقترحة';

  @override
  String get homeSavingsDeals => 'أفضل عروض التوفير';

  @override
  String get homeTrendingNow => 'الرائج الآن';

  @override
  String get homeNewArrivals => 'وصل حديثاً';

  @override
  String get homeAllProducts => 'جميع المنتجات';

  @override
  String get homeProductsLoadFailed => 'تعذر تحميل المنتجات.';

  @override
  String get homeLoadMoreFailed => 'تعذر تحميل المزيد. أعد المحاولة';

  @override
  String get homeNoMoreProducts => 'لا توجد منتجات إضافية';

  @override
  String get homeTryAgain => 'حاول مرة أخرى.';

  @override
  String get homeLoginToComment => 'يرجى تسجيل الدخول لإضافة تعليق';

  @override
  String get homeFeaturedOffers => 'عروض مميزة';

  @override
  String get homeShopFeatured => 'تسوق الآن من المنتجات المميزة';

  @override
  String homeFromBrand(Object brand) {
    return 'من $brand';
  }

  @override
  String get homeOfferBadge => 'عرض';

  @override
  String get homeFeaturedBadge => 'مميز';

  @override
  String get homeDiscountBadge => 'خصم';

  @override
  String get homeMenuTooltip => 'القائمة';

  @override
  String get productsNoMatches => 'لا توجد منتجات مطابقة';

  @override
  String get productsTryDifferentSearch => 'حاول تغيير المسميات أو البحث عن شيء آخر لنتائج أفضل.';

  @override
  String get productsSortBest => 'الأفضل';

  @override
  String get productsSortNewest => 'الأحدث';

  @override
  String get productsSortPriceLow => 'السعر: الأقل';

  @override
  String get productsSortPriceHigh => 'السعر: الأعلى';

  @override
  String get productsSortTopRated => 'الأعلى تقييماً';

  @override
  String get productsSortTrending => 'الرائج الآن';

  @override
  String get productsSortFlashDeals => 'العروض السريعة';

  @override
  String get productsSortAllDeals => 'كل العروض';

  @override
  String productsCount(Object count) {
    return '$count منتج';
  }

  @override
  String get productsLoading => 'جارٍ تحميل المنتجات...';

  @override
  String get productsSearchWithin => 'ابحث داخل المنتجات';

  @override
  String get productsLoadFailed => 'تعذر تحميل المنتجات حالياً.';

  @override
  String get productsLoginToComment => 'سجّل الدخول أولاً لإضافة تعليق';

  @override
  String productsDiscountPercent(Object percent) {
    return 'خصم $percent%';
  }

  @override
  String get productsLoadMoreFailed => 'فشل تحميل المزيد. حاول مجدداً';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsUpdating => 'جاري التحديث...';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsMineTab => 'إشعاراتي';

  @override
  String get notificationsAdminTab => 'إشعارات الإدارة';

  @override
  String get notificationsPermissionTitle => 'تفعيل الإشعارات';

  @override
  String get notificationsPermissionBody => 'نستخدم الإشعارات لإرسال تحديثات الطلبات وحالة التوصيل بشكل فوري.';

  @override
  String get notificationsLater => 'لاحقاً';

  @override
  String get notificationsContinue => 'متابعة';

  @override
  String get notificationsLoadFailed => 'تعذر تحميل الإشعارات.';

  @override
  String get notificationsApproved => 'تمت الموافقة على الطلب بنجاح.';

  @override
  String get notificationsRejected => 'تم رفض الطلب.';

  @override
  String get notificationsUnexpectedError => 'خطأ غير متوقع.';

  @override
  String get notificationsDecisionFailed => 'تعذر تنفيذ العملية. حاول مرة أخرى.';

  @override
  String get notificationsDecisionNoProof => 'لا يمكن قبول طلب شام كاش قبل رفع إيصال الدفع.';

  @override
  String get notificationsDecisionUnauthorized => 'انتهت جلسة الإدارة. يرجى تسجيل الدخول من جديد.';

  @override
  String get notificationsDecisionValidationFailed => 'تعذر قبول الطلب لأن بياناته غير مكتملة أو غير متوافقة.';

  @override
  String get notificationsDecisionServerUnavailable => 'خدمة الطلبات غير متاحة حاليًا. حاول لاحقًا.';

  @override
  String get notificationsDecisionInvalidOrder => 'رقم الطلب غير صالح.';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات حتى الآن.';

  @override
  String get notificationsAdminEmpty => 'لا توجد إشعارات إدارية حتى الآن.';

  @override
  String get notificationsCachedHint => 'تُعرض الإشعارات المخزنة. اسحب للأسفل للتحديث.';
}
