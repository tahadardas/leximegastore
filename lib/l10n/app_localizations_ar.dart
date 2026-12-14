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
  String get homeHeaderTitle =>
      'اكتشف ترتيب المنتجات المختارة بعناية في كل قسم';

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
  String get loginSessionExpired =>
      'انتهت صلاحية الجلسة. يرجى تسجيل الدخول بكلمة المرور.';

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
  String get checkoutLeaveBody =>
      'لديك بيانات غير محفوظة. هل تريد العودة إلى السلة؟';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get checkoutLeaveAction => 'مغادرة';

  @override
  String get ordersLoadFailed => 'تعذر تحميل الطلبات حالياً. حاول مرة أخرى.';

  @override
  String get ordersEmptyTitle => 'لا توجد طلبات بعد';

  @override
  String get ordersEmptyDesc =>
      'عند إتمام أول طلب سيظهر هنا مع الحالة والتفاصيل.';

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
  String get paymentInfoSteps =>
      'عد إلى السلة ثم اضغط \"إتمام الطلب\" للمتابعة.';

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
  String get categoriesIntro =>
      'تصفّح الأقسام الرئيسية ثم افتح الأقسام الفرعية من السهم.';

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
  String get productsTryDifferentSearch =>
      'حاول تغيير المسميات أو البحث عن شيء آخر لنتائج أفضل.';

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
  String get notificationsPermissionBody =>
      'نستخدم الإشعارات لإرسال تحديثات الطلبات وحالة التوصيل بشكل فوري.';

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
  String get notificationsDecisionFailed =>
      'تعذر تنفيذ العملية. حاول مرة أخرى.';

  @override
  String get notificationsDecisionNoProof =>
      'لا يمكن قبول طلب شام كاش قبل رفع إيصال الدفع.';

  @override
  String get notificationsDecisionUnauthorized =>
      'انتهت جلسة الإدارة. يرجى تسجيل الدخول من جديد.';

  @override
  String get notificationsDecisionValidationFailed =>
      'تعذر قبول الطلب لأن بياناته غير مكتملة أو غير متوافقة.';

  @override
  String get notificationsDecisionServerUnavailable =>
      'خدمة الطلبات غير متاحة حاليًا. حاول لاحقًا.';

  @override
  String get notificationsDecisionInvalidOrder => 'رقم الطلب غير صالح.';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات حتى الآن.';

  @override
  String get notificationsAdminEmpty => 'لا توجد إشعارات إدارية حتى الآن.';

  @override
  String get notificationsCachedHint =>
      'تُعرض الإشعارات المخزنة. اسحب للأسفل للتحديث.';

  @override
  String get cartTitle => 'سلة المشتريات';

  @override
  String get cartClearAction => 'إفراغ السلة';

  @override
  String get cartLoadError => 'تعذر تحميل السلة حالياً. حاول مجددًا.';

  @override
  String get cartClearConfirm => 'هل تريد حذف جميع المنتجات من السلة؟';

  @override
  String get cartClearConfirmAction => 'إفراغ';

  @override
  String get cartEmptyTitle => 'سلتك فارغة الآن';

  @override
  String get cartEmptySubtitle => 'ابدأ التسوق وأضف المنتجات التي تعجبك.';

  @override
  String get cartStartShopping => 'ابدأ التسوق';

  @override
  String get cartItemRemoved => 'تمت إزالة المنتج من السلة';

  @override
  String get commonRemove => 'إزالة';

  @override
  String cartSubtotalItems(Object count) {
    return 'المجموع الفرعي ($count عنصر)';
  }

  @override
  String get cartDiscountValue => 'قيمة الحسم';

  @override
  String get commonShipping => 'الشحن';

  @override
  String get cartShippingAtCheckout => 'سيتم تحديده في الدفع';

  @override
  String get commonTotal => 'الإجمالي';

  @override
  String get cartCheckout => 'إتمام الطلب';

  @override
  String cartCouponApplied(Object code) {
    return 'كود الحسم: $code';
  }

  @override
  String get cartCouponRemove => 'إزالة كود الحسم';

  @override
  String get cartCouponHint => 'أدخل كود الحسم';

  @override
  String get cartCouponSuccess => 'تم تطبيق كود الحسم بنجاح!';

  @override
  String get cartCouponError => 'تعذر تطبيق كود الحسم حالياً. حاول مرة أخرى.';

  @override
  String get commonApply => 'تطبيق';

  @override
  String get checkoutSelectCityFirst => 'اختر مدينة الشحن أولاً.';

  @override
  String get checkoutInvalidCityId => 'معرّف مدينة الشحن غير صالح.';

  @override
  String get checkoutLocationSet =>
      'تم تحديد موقع التوصيل. يمكنك تعديل حقول العنوان يدويًا.';

  @override
  String get checkoutLocationFailed =>
      'تعذر تحديد موقعك الحالي. يرجى إدخال العنوان يدويًا.';

  @override
  String get checkoutLocationUnavailable => 'الموقع غير متاح';

  @override
  String get checkoutLocationBlockedTitle => 'صلاحية الموقع محظورة';

  @override
  String get checkoutLocationBlockedBody =>
      'تم رفض صلاحية الموقع بشكل دائم. يمكنك المتابعة يدويًا أو فتح الإعدادات.';

  @override
  String get checkoutOpenSettings => 'فتح الإعدادات';

  @override
  String get checkoutLocationServicesOffTitle => 'خدمات الموقع متوقفة';

  @override
  String get checkoutLocationServicesOffBody =>
      'يرجى تفعيل خدمات الموقع لاستخدام تحديد العنوان عبر GPS. ويمكنك إدخال العنوان يدويًا.';

  @override
  String get checkoutEnableGps => 'تفعيل GPS';

  @override
  String get checkoutLocationDeniedTitle => 'تم رفض صلاحية الموقع';

  @override
  String get checkoutLocationDeniedBody =>
      'نستخدم موقعك لتسريع التوصيل. يمكنك منح الصلاحية أو متابعة إدخال العنوان يدويًا.';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonFieldRequired => 'هذا الحقل مطلوب';

  @override
  String get checkoutStepReviewCart => '1) مراجعة السلة';

  @override
  String checkoutQuantity(Object qty) {
    return 'الكمية: $qty';
  }

  @override
  String checkoutSubtotalLine(Object amount) {
    return 'المجموع الفرعي: $amount';
  }

  @override
  String get checkoutStepCity => '2) اختيار المدينة';

  @override
  String get checkoutCitiesError => 'تعذر تحميل المدن.';

  @override
  String get checkoutNoCities => 'لا توجد مدن متاحة حالياً.';

  @override
  String get checkoutShippingCity => 'مدينة الشحن';

  @override
  String get checkoutShippingCostLabel => 'تكلفة الشحن: ';

  @override
  String get checkoutStepRecipient => '3) بيانات المستلم';

  @override
  String get checkoutDeliveryLocation => 'موقع التوصيل';

  @override
  String get checkoutLocationHint => 'نستخدم موقعك لتسريع عملية التوصيل.';

  @override
  String get checkoutFirstName => 'الاسم الأول';

  @override
  String get checkoutLastName => 'الاسم الثاني';

  @override
  String get checkoutPhone => 'رقم الهاتف';

  @override
  String get checkoutPhoneRequired => 'رقم الهاتف مطلوب';

  @override
  String get checkoutPhoneInvalid => 'أدخل رقم هاتف صحيح';

  @override
  String get checkoutStreet => 'الشارع';

  @override
  String get checkoutAddressDetails => 'تفاصيل العنوان (اختياري)';

  @override
  String get checkoutDistrict => 'الحي / المنطقة (اختياري)';

  @override
  String get checkoutBuilding => 'المبنى / علامة مميزة (اختياري)';

  @override
  String get checkoutPostalCode => 'الرمز البريدي (اختياري)';

  @override
  String get checkoutDeliveryNotes => 'ملاحظات التوصيل (اختياري)';

  @override
  String get checkoutStepPayment => '4) طريقة الدفع';

  @override
  String get checkoutCod => 'الدفع عند الاستلام';

  @override
  String get checkoutShamCash => 'شام كاش';

  @override
  String get commonSubtotal => 'المجموع الفرعي';

  @override
  String get orderSuccessTitle => 'تم الطلب بنجاح!';

  @override
  String orderSuccessNumber(Object id) {
    return 'رقم الطلب: #$id';
  }

  @override
  String get orderSuccessBody => 'سيتم توصيل طلبك قريباً.\nالدفع عند الاستلام.';

  @override
  String get orderTrack => 'تتبع الطلب';

  @override
  String get orderReceipt => 'إيصال الطلب';

  @override
  String get commonBackHome => 'العودة للرئيسية';

  @override
  String get myOrdersRefreshFailed =>
      'تعذر تحديث الطلبات الآن. يتم عرض آخر نسخة متاحة.';

  @override
  String get orderStatusAwaitingPayment => 'بانتظار التحقق من الدفع';

  @override
  String get orderStatusAwaitingVerification => 'بانتظار التحقق';

  @override
  String get orderStatusProcessing => 'قيد المعالجة';

  @override
  String get orderStatusShipped => 'تم الشحن';

  @override
  String get orderStatusDelivered => 'تم التوصيل';

  @override
  String get orderStatusCompleted => 'مكتمل';

  @override
  String get orderStatusCancelled => 'ملغي';

  @override
  String get orderStatusFailed => 'فشل';

  @override
  String get orderStatusRefunded => 'مسترجع';

  @override
  String get checkoutGpsCoordinates => 'إحداثيات GPS';

  @override
  String get productDetailsTitle => 'تفاصيل المنتج';

  @override
  String get commonShare => 'مشاركة';

  @override
  String get commonFavorites => 'المفضلة';

  @override
  String get productLoadError => 'تعذر تحميل تفاصيل المنتج حالياً.';

  @override
  String productDiscountPercent(Object percent) {
    return 'خصم $percent%';
  }

  @override
  String productRatingSummary(Object rating, Object count) {
    return '$rating ($count تقييم)';
  }

  @override
  String get productChooseVariant => 'اختر نوع المنتج';

  @override
  String get productOptionsUnavailable => 'خيارات المنتج غير متاحة حالياً.';

  @override
  String get productOptionsLoadError => 'تعذر تحميل خيارات المنتج حالياً.';

  @override
  String get productYouMayLike => 'منتجات قد تعجبك';

  @override
  String get productLoginToComment => 'يرجى تسجيل الدخول لإضافة تعليق';

  @override
  String get productDescription => 'الوصف';

  @override
  String get productCustomerReviews => 'تقييمات العملاء';

  @override
  String get productAddReview => 'أضف تقييمك';

  @override
  String get productLoginToReview => 'سجّل للدخول للتقييم';

  @override
  String get productNoReviews => 'لا توجد تقييمات حتى الآن.';

  @override
  String get productReviewsLoadError => 'تعذر تحميل التقييمات حالياً.';

  @override
  String get productSimilar => 'منتجات مشابهة';

  @override
  String get productSimilarLoadError => 'تعذر تحميل المنتجات المشابهة حالياً.';

  @override
  String get productNoSimilar => 'لا توجد منتجات مشابهة حالياً.';

  @override
  String get productLoadingOptions => 'جاري تحميل الخيارات';

  @override
  String get productOptionsLoadFailedShort => 'تعذر تحميل الخيارات';

  @override
  String get productOutOfStock => 'غير متوفر';

  @override
  String get productSelectType => 'اختر النوع';

  @override
  String get productPriceUnavailable => 'السعر غير متاح';

  @override
  String get productAddToCart => 'أضف للسلة';

  @override
  String get productViewCart => 'عرض السلة';

  @override
  String get productSelectBeforeAdd =>
      'يرجى اختيار النوع أو اللون المطلوب قبل الإضافة للسلة.';

  @override
  String get productOptionUnavailable => 'هذا الخيار غير متوفر حالياً.';

  @override
  String get productUnavailable => 'هذا المنتج غير متاح حالياً.';

  @override
  String get productShareCopied =>
      'تعذر فتح نافذة المشاركة، تم نسخ رابط المنتج بدلاً من ذلك.';

  @override
  String get productShareFailed => 'تعذرت مشاركة المنتج حالياً. حاول مرة أخرى.';

  @override
  String get loginRequiredTitle => 'تسجيل الدخول مطلوب';

  @override
  String get productLoginToRateBody =>
      'يرجى تسجيل الدخول لإضافة تقييم لهذا المنتج.';

  @override
  String get commonSignIn => 'تسجيل الدخول';

  @override
  String get commonLater => 'لاحقاً';

  @override
  String get productReviewSubmitFailed =>
      'تعذر إرسال المراجعة حالياً. حاول لاحقاً.';

  @override
  String get productReviewSubmitted => 'تم إرسال مراجعتك بنجاح.';

  @override
  String get productAddNewReview => 'أضف مراجعة جديدة';

  @override
  String get productWriteComment => 'اكتب تعليقك عن المنتج';

  @override
  String get productCommentRequired => 'يرجى كتابة التعليق';

  @override
  String get commonSend => 'إرسال';

  @override
  String productSave(Object amount) {
    return 'وفّر $amount';
  }

  @override
  String get productDiscountLabel => 'خصم';

  @override
  String get productPriceMayChange =>
      'السعر غير متاح حالياً، قد يتغير بعد اختيار نوع المنتج أو الكمية.';

  @override
  String get productChooseAttribute => 'اختر السمة';

  @override
  String get productChooseSuitableType => 'اختر النوع المناسب';

  @override
  String get trustSecurePayment => 'دفع آمن 100%';

  @override
  String trustFreeShippingOver(Object amount) {
    return 'شحن مجاني فوق $amount';
  }

  @override
  String get trustFreeShippingQualified =>
      'ممتاز! أنت مؤهل الآن للشحن المجاني.';

  @override
  String trustFreeShippingLeft(Object amount) {
    return 'أضف بقيمة $amount لتحصل على شحن مجاني.';
  }

  @override
  String orderDetailsTitleNumber(Object number) {
    return 'تفاصيل الطلب #$number';
  }

  @override
  String commonErrorWithDetails(Object error) {
    return 'حدث خطأ: $error';
  }

  @override
  String get orderDetailsTitle => 'تفاصيل الطلب';

  @override
  String get orderInvalidNumber => 'رقم الطلب غير صالح.';

  @override
  String orderDetailsLoadError(Object error) {
    return 'تعذر تحميل تفاصيل الطلب: $error';
  }

  @override
  String get orderShareTracking => 'مشاركة تتبع الطلب';

  @override
  String get orderStatusTitle => 'حالة الطلب';

  @override
  String get orderDate => 'تاريخ الطلب';

  @override
  String get orderInvoiceNumber => 'رقم الفاتورة';

  @override
  String orderProductsCount(Object count) {
    return 'المنتجات ($count)';
  }

  @override
  String orderItemDiscount(Object amount) {
    return 'خصم: $amount';
  }

  @override
  String get orderShippingCost => 'تكلفة الشحن';

  @override
  String get orderGrandTotal => 'الإجمالي الكلي';

  @override
  String get orderConfirmReceived => 'تم استلام الطلب بنجاح';

  @override
  String get orderRejectReceipt => 'رفض استلام الطلب';

  @override
  String get orderViewInvoice => 'عرض الفاتورة الإلكترونية';

  @override
  String get orderExportPdf => 'تصدير بصيغة PDF';

  @override
  String get orderReorder => 'إعادة طلب هذه المنتجات';

  @override
  String get orderReorderAdded => 'تمت إضافة جميع المنتجات إلى السلة';

  @override
  String get orderConfirmReceiptTitle => 'تأكيد الاستلام';

  @override
  String get orderConfirmReceiptBody => 'هل أنت متأكد أنك استلمت الطلب بنجاح؟';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get orderReceiptConfirmed => 'تم تأكيد استلام الطلب';

  @override
  String get orderRejectReasonPrompt =>
      'يرجى ذكر سبب رفض استلام الطلب (إجباري):';

  @override
  String get orderRejectReasonHint =>
      'مثلاً: المنتجات تالفة، الطلب غير مكتمل...';

  @override
  String get orderRejectReasonRequired => 'يرجى إدخال سبب الرفض';

  @override
  String get orderRejectConfirm => 'تأكيد الرفض';

  @override
  String get orderRejectRecorded => 'تم تسجيل رفض استلام الطلب';

  @override
  String orderExportFailed(Object error) {
    return 'تعذر تصدير الفاتورة: $error';
  }

  @override
  String get trackReceived => 'تم الاستلام';

  @override
  String get trackConfirmed => 'تم التأكيد';

  @override
  String get trackPreparing => 'قيد التجهيز';

  @override
  String get trackReadyToShip => 'جاهز للشحن';

  @override
  String get trackOutForDelivery => 'قيد التوصيل';

  @override
  String get trackDelivered => 'تم التسليم';

  @override
  String get trackEnterOrderNumber => 'يرجى إدخال رقم الطلب.';

  @override
  String get trackAccepted => 'تم قبول طلبك وسيتم تجهيزه.';

  @override
  String get trackRejected =>
      'تم رفض الطلب. راجع تفاصيل الطلب أو تواصل مع الدعم.';

  @override
  String get trackNotFound => 'الطلب غير موجود.';

  @override
  String get trackTooManyAttempts => 'تم تجاوز عدد المحاولات. حاول لاحقاً.';

  @override
  String get trackRefreshFailed => 'تعذر تحديث حالة الطلب حالياً.';

  @override
  String get trackNoData => 'لا توجد بيانات للعرض.';

  @override
  String get commonRefresh => 'تحديث';

  @override
  String trackOrderNumber(Object number) {
    return 'الطلب #$number';
  }

  @override
  String get trackStages => 'مراحل الطلب';

  @override
  String get trackInProgressNow => 'جاري الآن';

  @override
  String get trackUpdateDetails => 'تفاصيل التحديثات';

  @override
  String get trackNoUpdates => 'لا توجد تحديثات بعد.';

  @override
  String get trackMessages => 'رسائل الطلب';

  @override
  String get trackDeliveryFailed => 'فشل التوصيل';

  @override
  String get trackReturned => 'مرتجع';

  @override
  String get trackAcceptedShort => 'مقبول';

  @override
  String get trackRejectedShort => 'مرفوض';

  @override
  String get trackAwaitingDecision => 'بانتظار القرار';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get accountMyAccount => 'حسابي';

  @override
  String get accountManage => 'إدارة حسابك';

  @override
  String get accountSignInOrCreate => 'سجّل الدخول أو أنشئ حساباً جديداً';

  @override
  String get authSignInFailedRetry => 'تعذر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get authLastName => 'الاسم الأخير';

  @override
  String get authPhoneInvalid => 'رقم الهاتف غير صحيح';

  @override
  String get authAddressOptional => 'العنوان (اختياري)';

  @override
  String get authCityOptional => 'المدينة (اختياري)';

  @override
  String get authPasswordMin6 => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authRegisterFailedRetry => 'تعذر إنشاء الحساب. حاول مرة أخرى.';

  @override
  String get authAddress => 'العنوان';

  @override
  String get authCity => 'المدينة';

  @override
  String get authUserLoginTitle => 'تسجيل دخول المستخدم';

  @override
  String get authIdentifierLabel => 'البريد أو اسم المستخدم أو رقم الهاتف';

  @override
  String get authIdentifierRequired => 'الرجاء إدخال البريد أو اسم المستخدم';

  @override
  String get authPasswordHint => 'أدخل كلمة المرور';

  @override
  String get authPasswordRequired => 'كلمة المرور مطلوبة';

  @override
  String get authNoAccountCreate => 'ليس لديك حساب؟ إنشاء حساب جديد';

  @override
  String get authSignInFailed => 'فشل تسجيل الدخول، حاول مرة أخرى.';

  @override
  String get authServerUnreachable => 'تعذر الاتصال بالخادم. تحقق من الشبكة.';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authEmailRequired => 'الرجاء إدخال البريد الإلكتروني';

  @override
  String get authEmailInvalid => 'بريد إلكتروني غير صالح';

  @override
  String get authVerificationCode => 'رمز التحقق';

  @override
  String get authCodeRequired => 'الرجاء إدخال رمز التحقق';

  @override
  String get authCode6Digits => 'رمز التحقق يتكون من 6 أرقام';

  @override
  String get authNewPassword => 'كلمة المرور الجديدة';

  @override
  String get authEnterPassword => 'الرجاء إدخال كلمة المرور';

  @override
  String get authPleaseConfirmPassword => 'الرجاء تأكيد كلمة المرور';

  @override
  String get authPasswordsMismatchPlural => 'كلمات المرور غير متطابقة';

  @override
  String get authBackToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authEnterVerificationCode => 'أدخل رمز التحقق';

  @override
  String get authNewPasswordTitle => 'كلمة مرور جديدة';

  @override
  String get authForgotStep0 => 'أدخل بريدك الإلكتروني وسنرسل لك رمز التحقق';

  @override
  String get authForgotStep1 =>
      'أدخل الرمز المكون من 6 أرقام الذي أرسلناه إلى بريدك';

  @override
  String get authForgotStep2 => 'أدخل كلمة المرور الجديدة';

  @override
  String get authSendCode => 'إرسال رمز التحقق';

  @override
  String get authVerify => 'تحقق';

  @override
  String get authSetPassword => 'تعيين كلمة المرور';

  @override
  String get authCodeSent => 'تم إرسال رمز التحقق إلى بريدك الإلكتروني';

  @override
  String get authPasswordChanged =>
      'تم تغيير كلمة المرور بنجاح. يمكنك تسجيل الدخول الآن.';

  @override
  String get commonGenericError => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get profileNotifications => 'الإشعارات';

  @override
  String get profileMyOrders => 'طلباتي';

  @override
  String get profileTrackOrder => 'تتبع طلب';

  @override
  String get profileSupport => 'الدعم';

  @override
  String get profileUpdateData => 'تحديث البيانات';

  @override
  String get profileUpdateDataSubtitle =>
      'تعديل العنوان ورقم الهاتف وبيانات الحساب';

  @override
  String get profileDeleteAccount => 'حذف الحساب';

  @override
  String get profileDeleteAccountSubtitle =>
      'طلب حذف الحساب من الخادم بشكل نهائي';

  @override
  String get profileSignInSubtitle =>
      'الدخول إلى حسابك لاستخدام بياناتك مباشرة عند الطلب';

  @override
  String get profileRegisterSubtitle =>
      'سجّل حساباً جديداً إذا لم يكن لديك حساب';

  @override
  String get profileSignOut => 'تسجيل الخروج';

  @override
  String get profileSignOutSubtitle => 'إنهاء الجلسة الحالية';

  @override
  String get profileSignedOut => 'تم تسجيل الخروج.';

  @override
  String get profileDeleteWarning =>
      'حذف الحساب إجراء نهائي وقد يؤدي إلى فقدان بيانات الحساب والطلبات المرتبطة به. لا يمكن تنفيذ الحذف محلياً فقط، ويجب أن يؤكده الخادم.';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get profileAccountDeleted => 'تم حذف الحساب وتسجيل الخروج.';

  @override
  String get profileDeleteFailed =>
      'تعذر حذف الحساب حالياً. حاول لاحقاً أو تواصل مع الدعم.';

  @override
  String get profileDeleteConfirmTitle => 'تأكيد حذف الحساب';

  @override
  String get profileAccountData => 'بيانات الحساب';

  @override
  String get profileName => 'الاسم';

  @override
  String get profileEmail => 'البريد';

  @override
  String get profilePhone => 'الهاتف';

  @override
  String get profileNotAdded => 'غير مضاف';

  @override
  String get profileSecurity => 'الأمان';

  @override
  String get profileSignInFirst => 'سجّل الدخول أولاً';

  @override
  String get profileLockEnabled => 'مفعّل - انقر للإدارة';

  @override
  String get profileLockDisabled => 'غير مفعّل - انقر للتفعيل';

  @override
  String get profileAppLock => 'قفل التطبيق';

  @override
  String get profileChangePhoto => 'تغيير الصورة الشخصية';

  @override
  String get profileDisplayName => 'الاسم المعروض';

  @override
  String get profileUsername => 'اسم المستخدم';

  @override
  String get profileUseMyLocation => 'استخدام موقعي الحالي';

  @override
  String get profileSaveChanges => 'حفظ التغييرات';

  @override
  String get profileAddressFilled => 'تم تعبئة العنوان من موقعك الحالي.';

  @override
  String get profileSaved => 'تم حفظ التغييرات بنجاح.';

  @override
  String get profilePhotoUpdated => 'تم تحديث الصورة الشخصية.';

  @override
  String get authEmailRequiredShort => 'البريد الإلكتروني مطلوب';

  @override
  String get authEmailInvalidShort => 'البريد الإلكتروني غير صحيح';

  @override
  String get profileUpdateFailed => 'تعذر تحديث البيانات. حاول مرة أخرى.';

  @override
  String get searchClearHistoryTitle => 'مسح سجل البحث';

  @override
  String get searchClearHistoryBody => 'حذف جميع عمليات البحث الأخيرة؟';

  @override
  String get searchClearAll => 'مسح الكل';

  @override
  String get commonBack => 'رجوع';

  @override
  String get searchHint => 'ابحث عن المنتجات...';

  @override
  String get searchClear => 'مسح';

  @override
  String get searchRecent => 'عمليات البحث الأخيرة';

  @override
  String get searchNoRecent => 'لا توجد عمليات بحث حديثة بعد.';

  @override
  String get searchTrending => 'الأكثر رواجاً';

  @override
  String get searchMin2Chars => 'اكتب حرفين على الأقل لعرض الاقتراحات.';

  @override
  String get searchSuggestionsError => 'تعذر تحميل الاقتراحات حالياً.';

  @override
  String searchNoResultsFor(Object query) {
    return 'لا توجد نتائج لـ \"$query\"';
  }

  @override
  String get searchTryDifferent => 'جرّب كلمات بحث مختلفة';

  @override
  String get searchSuggestions => 'اقتراحات البحث';

  @override
  String get searchProducts => 'المنتجات';

  @override
  String get searchCategories => 'الأقسام';

  @override
  String get searchNoResultsTryAgain =>
      'لم يتم العثور على نتائج. جرّب كلمة مختلفة.';

  @override
  String get sortNewest => 'الأحدث';

  @override
  String get sortPriceLowHigh => 'السعر: من الأقل إلى الأعلى';

  @override
  String get sortPriceHighLow => 'السعر: من الأعلى إلى الأقل';

  @override
  String get sortTopRated => 'الأعلى تقييماً';

  @override
  String get sortOnSale => 'ضمن التخفيضات';

  @override
  String get sortMostRelevant => 'الأكثر صلة';

  @override
  String searchFilterLabel(Object label) {
    return 'تصفية: $label';
  }

  @override
  String get cardUnavailableToBuy => 'هذا المنتج غير متاح للشراء حالياً';

  @override
  String get cardAddToCartFailed =>
      'تعذر إضافة المنتج إلى السلة حالياً. حاول مجددًا.';

  @override
  String get cardPrice => 'السعر';

  @override
  String get cardComments => 'التعليقات';

  @override
  String get cardTrending => 'رائج';

  @override
  String get variationPickTitle => 'اختر اللون / التنوع';

  @override
  String get variationNone =>
      'عذراً، لا يوجد تنوعات متوفرة حالياً لهذه المنتجات.';

  @override
  String get addToCart => 'إضافة إلى السلة';

  @override
  String variationFetchError(Object error) {
    return 'خطأ في جلب البيانات: $error';
  }

  @override
  String get addToCartSelectOptions => 'تحديد الخيارات';

  @override
  String get addToCartInCart => 'موجود في السلة';

  @override
  String get errorTechnicalDetails => 'تفاصيل تقنية (للمطور)';

  @override
  String orderShareStatus(Object status) {
    return 'الحالة: $status';
  }

  @override
  String orderShareDate(Object date) {
    return 'التاريخ: $date';
  }

  @override
  String orderShareItemCount(Object count) {
    return 'عدد المنتجات: $count';
  }

  @override
  String orderShareSubtotal(Object amount) {
    return 'المجموع الفرعي: $amount';
  }

  @override
  String orderShareShipping(Object amount) {
    return 'تكلفة الشحن: $amount';
  }

  @override
  String orderShareTotal(Object amount) {
    return 'الإجمالي الكلي: $amount';
  }

  @override
  String get orderShareProducts => 'المنتجات:';

  @override
  String get orderShareNoProducts => '- لا توجد منتجات في هذا الطلب';

  @override
  String get commonProduct => 'منتج';

  @override
  String orderShareMoreItems(Object count) {
    return '- ... و$count منتج آخر';
  }

  @override
  String orderShareTrackSubject(Object id) {
    return 'تتبع الطلب #$id';
  }

  @override
  String orderShareTrackText(Object url) {
    return 'تتبع طلبك: $url';
  }

  @override
  String invoiceShareText(Object url) {
    return 'الفاتورة: $url';
  }

  @override
  String invoiceShareSubject(Object id) {
    return 'فاتورة الطلب #$id';
  }

  @override
  String ticketShareText(Object url) {
    return 'تذكرة الدعم: $url';
  }

  @override
  String ticketShareSubject(Object id) {
    return 'تذكرة دعم #$id';
  }

  @override
  String get commonUnknown => 'غير معروف';

  @override
  String get orderStatusPending => 'قيد الانتظار';

  @override
  String get orderStatusOutForDelivery => 'خرج للتسليم';

  @override
  String get youMayAlsoLike => 'قد يعجبك أيضاً';

  @override
  String get pickedForYou => 'مختار لك';

  @override
  String categoryProductCount(Object count) {
    return '$count منتج';
  }

  @override
  String get categoryCollapse => 'إغلاق الأقسام الفرعية';

  @override
  String get categoryExpand => 'عرض الأقسام الفرعية';

  @override
  String get trackEnterOrderLabel => 'أدخل رقم الطلب';

  @override
  String get trackOrderNumberRequired => 'الرجاء إدخال رقم الطلب';

  @override
  String get trackOrderNumberInvalid => 'رقم الطلب غير صالح';

  @override
  String get trackAction => 'تتبع';

  @override
  String get trackFailed => 'تعذر تتبع الطلب. تحقق من الرقم وحاول مرة أخرى.';

  @override
  String get pendingOrdersTitle => 'الطلبات المعلقة';

  @override
  String get pendingOrderSent => 'تم إرسال طلبك بنجاح';

  @override
  String get pendingOrderInfo =>
      'سيظهر طلبك ضمن صفحة الطلبات المعلقة حتى يتم التحقق من الدفع من قبل الإدارة.';

  @override
  String get pendingOrderNotify => 'سيصلك إشعار فور صدور القرار (قبول أو رفض).';

  @override
  String get pendingOrderViewStatus => 'عرض حالة الطلب';

  @override
  String get commonBackToHome => 'العودة إلى الرئيسية';

  @override
  String get productsLoadError => 'تعذر تحميل المنتجات حالياً.';

  @override
  String get productsEmpty => 'لا توجد منتجات حالياً';

  @override
  String get productsEmptySectionSoon => 'سيتم إضافة منتجات لهذا القسم قريباً.';

  @override
  String get alertSuccess => 'تم بنجاح';

  @override
  String get alertError => 'حدث خطأ';

  @override
  String get alertWarning => 'تحذير';

  @override
  String get alertInfo => 'معلومة';

  @override
  String get alertOk => 'حسنًا';

  @override
  String get alertLoading => 'جاري التحميل...';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع.';

  @override
  String get errorNoInternet => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get errorSlowConnection => 'الاتصال بطيء. حاول مرة أخرى.';

  @override
  String get errorLoginRequired => 'يلزم تسجيل الدخول للمتابعة.';

  @override
  String get errorContentUnavailable => 'المحتوى المطلوب غير متوفر.';

  @override
  String get errorServer => 'حدث خطأ بالخادم. حاول لاحقاً.';

  @override
  String get errorItemNotFound => 'العنصر المطلوب غير موجود.';

  @override
  String get errorInvalidData => 'البيانات المدخلة غير صالحة.';

  @override
  String get errorServiceUnavailable => 'الخدمة غير متاحة حالياً. حاول لاحقاً.';

  @override
  String get lockForcedLogout => 'تم تسجيل خروجك بسبب محاولات فاشلة متكررة.';

  @override
  String get lockBiometricBlocked => 'البصمة محظورة مؤقتًا. استخدم رمز PIN.';

  @override
  String get lockBiometricFailed =>
      'لم يتم التعرف على البصمة. حاول مرة أخرى أو استخدم PIN.';

  @override
  String get lockEnterPin => 'أدخل رمز PIN';

  @override
  String get lockUnlockSubtitle => 'لفتح التطبيق والمتابعة';

  @override
  String lockCooldown(Object seconds) {
    return 'محاولات كثيرة — انتظر $seconds ثانية';
  }

  @override
  String get lockWrongPin => 'رمز PIN غير صحيح';

  @override
  String get lockUseBiometric => 'الدخول بالبصمة';

  @override
  String get lockForgotPin => 'نسيت رمز PIN؟';

  @override
  String get reauthEnterPassword => 'يرجى إدخال كلمة المرور.';

  @override
  String get reauthNoAccount => 'لا يوجد حساب مسجّل حاليًا.';

  @override
  String get reauthWrongPassword => 'كلمة المرور غير صحيحة. حاول مرة أخرى.';

  @override
  String get reauthTitle => 'إعادة التحقق';

  @override
  String get reauthSubtitle => 'أدخل كلمة مرور حسابك لإعادة إنشاء رمز PIN.';

  @override
  String get shamStoreName => 'متجر ليكسي ميجا';

  @override
  String get shamInstructions =>
      'اكتب رقم الطلب في ملاحظات التحويل ثم ارفع صورة الإيصال.';

  @override
  String get shamNoticeTitle => 'تنبيه';

  @override
  String get shamNoticeBody =>
      'إذا لم ترفع إثبات الدفع الآن، فطلبك محفوظ في القائمة الجانبية ضمن صفحة \"شام كاش غير المكتملة\".';

  @override
  String get shamConfigLoadFailed => 'تعذر تحميل إعدادات شام كاش حالياً.';

  @override
  String get shamPhoneRequired => 'رقم الهاتف مطلوب قبل رفع إثبات الدفع.';

  @override
  String get shamUploadSuccess => 'تم رفع إثبات الدفع بنجاح.';

  @override
  String get shamUploadFailed => 'تعذر رفع إثبات الدفع حالياً. حاول مجدداً.';

  @override
  String get shamUploadInProgress => 'جاري رفع إثبات الدفع لهذا الطلب بالفعل.';

  @override
  String get shamPaymentTitle => 'الدفع عبر شام كاش';

  @override
  String get shamConfigLoadFailedShort => 'تعذر تحميل إعدادات شام كاش.';

  @override
  String get shamQrUnavailable => 'QR غير متوفر حالياً';

  @override
  String get shamOrderNumberCopied => 'تم نسخ رقم الطلب';

  @override
  String get shamBarcodeText => 'نص الباركود (انسخه والصقه في شام كاش)';

  @override
  String get shamCopyBarcode => 'نسخ الباركود';

  @override
  String get shamBarcodeCopied => 'تم نسخ نص الباركود';

  @override
  String get shamPaymentProof => 'إثبات الدفع';

  @override
  String get shamUploadReceipt => 'رفع صورة الإيصال';

  @override
  String get shamChangeImage => 'تغيير الصورة';

  @override
  String get shamSendReceipt => 'إرسال الإيصال';

  @override
  String get supportTicketsTitle => 'تذاكر الدعم الفني';

  @override
  String get supportNoTicketsNow => 'لا توجد تذاكر حالياً';

  @override
  String get supportCreateNewTicket => 'إنشاء تذكرة جديدة';

  @override
  String get commonCustomer => 'عميل';

  @override
  String get supportMyTickets => 'تذاكري';

  @override
  String get supportCreateTicket => 'إنشاء تذكرة';

  @override
  String supportTicketNumber(Object id) {
    return 'تذكرة #$id';
  }

  @override
  String get supportNoTicketsYet => 'لا توجد تذاكر بعد';

  @override
  String get supportCreateHint => 'أنشئ تذكرة جديدة وسيتم الرد عليك بأسرع وقت.';

  @override
  String get legalConsentTitle => 'الموافقة على الشروط والخصوصية';

  @override
  String get legalConsentIntro =>
      'قبل استخدام التطبيق، نحتاج موافقتك على طريقة التعامل مع البيانات اللازمة لتشغيل المتجر وخدمة الطلبات.';

  @override
  String get legalDataCollectedTitle => 'البيانات التي قد نجمعها';

  @override
  String get legalDataCollectedBody =>
      'الاسم، رقم الهاتف، العنوان، المدينة، بيانات الطلبات، السلة، المفضلة، بيانات الدفع أو إثبات الدفع عند الحاجة، رمز إشعارات الجهاز، وبيانات تقنية وسجلات أخطاء لتحسين الاستقرار.';

  @override
  String get legalDataWhyTitle => 'سبب جمع البيانات';

  @override
  String get legalDataWhyBody =>
      'إنشاء الحساب، إتمام الطلبات، التوصيل، الدعم، الإشعارات المتعلقة بالطلبات، تحسين الأداء، منع الأخطاء، وتأمين الحساب.';

  @override
  String get legalPasswordTitle => 'كلمة المرور والجلسة';

  @override
  String get legalPasswordBody =>
      'كلمة المرور لا تُعرض داخل التطبيق، ويتم التعامل مع الجلسة عبر tokens آمنة.';

  @override
  String get legalLocationTitle => 'الموقع';

  @override
  String get legalLocationBody =>
      'لا نطلب الموقع إلا عندما تختار بنفسك استخدام موقعي لتعبئة العنوان.';

  @override
  String get legalAgreeContinue => 'أوافق وأتابع';

  @override
  String get legalPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get legalTermsOfUse => 'شروط الاستخدام';

  @override
  String get legalHubTitle => 'الشروط والخصوصية';

  @override
  String get legalHubIntro =>
      'يمكنك مراجعة شروط استخدام التطبيق وسياسة الخصوصية في أي وقت.';

  @override
  String get legalPrivacySubtitle =>
      'ما البيانات التي نجمعها ولماذا وكيف نحميها';

  @override
  String get legalTermsSubtitle =>
      'قواعد استخدام التطبيق والطلبات والدفع والتوصيل';

  @override
  String get badgeNewArrival => 'وصل حديثا';

  @override
  String get badgeBestSeller => 'الأكثر مبيعا';

  @override
  String get badgeTrendingNow => 'الرائج الآن';

  @override
  String get badgePopular => 'محبوب';

  @override
  String get quickOffersTitle => 'عروض سريعة';

  @override
  String get quickOffersEnded => 'انتهى';

  @override
  String quickOffersEndsIn(Object duration) {
    return 'ينتهي خلال $duration';
  }

  @override
  String get shippingCitiesLoadFailed => 'فشل تحميل المدن';

  @override
  String get shippingNoCities => 'لا توجد مدن متاحة';

  @override
  String get shippingSelectCity => 'اختر المدينة';

  @override
  String get deepLinkOpening => 'جاري فتح صفحة المنتج...';

  @override
  String get deepLinkOpenFailedShort => 'تعذر فتح المنتج من الرابط.';

  @override
  String get deepLinkInvalid => 'رابط المنتج غير صالح.';

  @override
  String get deepLinkNotFound => 'لم نتمكن من العثور على هذا المنتج.';

  @override
  String get deepLinkOpenFailed => 'تعذر فتح المنتج من الرابط حالياً.';

  @override
  String get ticketCatShipping => 'الشحن';

  @override
  String get ticketCatPayment => 'الدفع';

  @override
  String get ticketCatTechnical => 'مشكلة تقنية';

  @override
  String get ticketCatOther => 'أخرى';

  @override
  String get ticketPriLow => 'منخفضة';

  @override
  String get ticketPriMedium => 'متوسطة';

  @override
  String get ticketPriHigh => 'عالية';

  @override
  String get ticketPriUrgent => 'عاجلة';

  @override
  String get ticketCreateFailed => 'تعذر إنشاء التذكرة حالياً.';

  @override
  String get ticketCreated => 'تم إنشاء التذكرة بنجاح';

  @override
  String get ticketContactSupport => 'تواصل مع الدعم';

  @override
  String get ticketNameInvalid => 'يرجى إدخال الاسم بشكل صحيح';

  @override
  String get ticketPhoneInvalid => 'يرجى إدخال رقم هاتف صحيح';

  @override
  String get ticketEmailOptional => 'البريد الإلكتروني (اختياري)';

  @override
  String get ticketSubject => 'عنوان المشكلة';

  @override
  String get ticketSubjectRequired => 'عنوان المشكلة مطلوب';

  @override
  String get ticketDetails => 'تفاصيل المشكلة';

  @override
  String get ticketDetailsHint => 'اكتب تفاصيل واضحة للمشكلة...';

  @override
  String get ticketDetailsMin =>
      'يرجى كتابة تفاصيل المشكلة (10 أحرف على الأقل).';

  @override
  String get ticketType => 'نوع المشكلة';

  @override
  String get ticketPriority => 'الأولوية';

  @override
  String get ticketCatGeneral => 'استفسار عام';

  @override
  String get ticketCatBilling => 'الفواتير والمدفوعات';

  @override
  String get ticketCatOrders => 'الطلبات والشحن';

  @override
  String get errorUnexpectedShort => 'حدث خطأ غير متوقع';

  @override
  String get ticketSubjectHint => 'لخص المشكلة في بضع كلمات';

  @override
  String get ticketSubjectRequiredPlease => 'يرجى إدخال عنوان المشكلة';

  @override
  String get ticketSubjectShort => 'العنوان قصير جداً';

  @override
  String get ticketCategory => 'التصنيف';

  @override
  String get ticketDetailsHint2 => 'اشرح المشكلة بالتفصيل...';

  @override
  String get ticketDetailsRequired => 'يرجى إدخال تفاصيل المشكلة';

  @override
  String get ticketDetailsMoreDetail =>
      'يرجى كتابة وصف أكثر تفصيلاً (10 أحرف على الأقل)';

  @override
  String get ticketCreateAction => 'إنشاء التذكرة';

  @override
  String get ticketAccessLogin =>
      'تعذر الوصول إلى التذكرة. يرجى تسجيل الدخول ثم إعادة المحاولة.';

  @override
  String get ticketLoadFailed => 'تعذر تحميل التذكرة.';

  @override
  String get ticketNewReply => 'رد جديد من الدعم';

  @override
  String get ticketAccessFailed => 'تعذر الوصول إلى التذكرة.';

  @override
  String get ticketSendFailed => 'تعذر إرسال الرسالة.';

  @override
  String get ticketAttachmentUploaded => 'تم رفع المرفق بنجاح.';

  @override
  String get ticketAttachmentFailed => 'تعذر رفع المرفق.';

  @override
  String get ticketClosedRated => 'تم إغلاق التذكرة وحفظ التقييم.';

  @override
  String get ticketRatingFailed => 'تعذر إرسال التقييم حالياً.';

  @override
  String get ticketSupportTicket => 'تذكرة الدعم';

  @override
  String get ticketDataLoadFailed => 'تعذر تحميل بيانات التذكرة.';

  @override
  String get ticketCloseAndRate => 'إغلاق التذكرة وتقييم الدعم';

  @override
  String get ticketMessageHint => 'اكتب رسالتك...';

  @override
  String ticketStatusLine(Object status) {
    return 'الحالة: $status';
  }

  @override
  String get ticketPdfFile => 'ملف PDF';

  @override
  String get ticketImageAttached => 'صورة مرفقة';

  @override
  String get ticketRateSupport => 'قيّم تجربة الدعم';

  @override
  String get ticketCloseWithRating => 'إغلاق التذكرة مع التقييم';

  @override
  String get ticketNoteOptional => 'أضف ملاحظتك (اختياري)';

  @override
  String get ticketSaveRating => 'حفظ التقييم';

  @override
  String get ticketClose => 'إغلاق التذكرة';

  @override
  String get ticketsLoadFailed => 'تعذر تحميل التذاكر.';

  @override
  String get ticketFetchFailed => 'تعذر جلب بيانات التذكرة.';

  @override
  String get ticketCloseFailed => 'تعذر إغلاق التذكرة حالياً.';

  @override
  String get ticketRefreshFailed => 'تعذر تحديث المحادثة.';

  @override
  String get termsUseTitle => 'استخدام التطبيق';

  @override
  String get termsUseBody1 =>
      'يستخدم التطبيق لتصفح المنتجات، إنشاء الحساب، إدارة الطلبات، التواصل مع الدعم، واستلام تحديثات مرتبطة بالطلبات.';

  @override
  String get termsUseBody2 =>
      'يجب استخدام التطبيق بطريقة قانونية ودون محاولة تعطيل الخدمة أو إساءة استخدامها.';

  @override
  String get termsAccountsTitle => 'الحسابات';

  @override
  String get termsAccountsBody1 =>
      'يتحمل المستخدم مسؤولية صحة البيانات التي يقدمها، مثل الاسم ورقم الهاتف والعنوان، ومسؤولية الحفاظ على سرية بيانات الدخول.';

  @override
  String get termsOrdersTitle => 'الطلبات والأسعار والعروض';

  @override
  String get termsOrdersBody1 =>
      'تعرض الأسعار والعروض بحسب البيانات المتاحة من المتجر. قد تكون بعض العروض محدودة بوقت أو كمية، وتظهر فقط عندما تكون فعالة.';

  @override
  String get termsOrdersBody2 =>
      'قد يتغير توفر المنتجات أو السعر قبل تأكيد الطلب النهائي بحسب مخزون المتجر وسياساته.';

  @override
  String get termsPaymentTitle => 'الدفع والتوصيل';

  @override
  String get termsPaymentBody1 =>
      'يعتمد الدفع والتوصيل على الطرق المتاحة داخل التطبيق وفي مناطق الخدمة. قد يطلب المتجر إثبات دفع عند اختيار طريقة دفع تتطلب ذلك.';

  @override
  String get termsPaymentBody2 =>
      'يجب إدخال عنوان ورقم هاتف صحيحين لتسهيل التواصل والتوصيل.';

  @override
  String get termsCancelTitle => 'الإلغاء والاسترجاع';

  @override
  String get termsCancelBody =>
      'تخضع طلبات الإلغاء أو الاسترجاع لسياسة المتجر وحالة الطلب وطبيعة المنتج. يمكن التواصل مع الدعم للاستفسار عن الطلبات الجارية.';

  @override
  String get termsLiabilityTitle => 'حدود المسؤولية';

  @override
  String get termsLiabilityBody =>
      'نبذل جهدًا للحفاظ على دقة البيانات واستقرار الخدمة، لكن قد تحدث أخطاء تقنية أو تغييرات في التوفر. لا يتحمل التطبيق مسؤولية أي استخدام مخالف أو بيانات غير صحيحة يدخلها المستخدم.';

  @override
  String get termsContactTitle => 'التواصل';

  @override
  String get termsContactBody =>
      'يمكن التواصل مع الدعم من داخل التطبيق لأي سؤال عن الطلبات، الحساب، الدفع، التوصيل، أو هذه الشروط.';

  @override
  String get termsFooter =>
      'باستخدامك التطبيق فإنك توافق على هذه الشروط المبسطة الخاصة بمتجر إلكتروني.';

  @override
  String get privacyCollectTitle => 'البيانات التي نجمعها';

  @override
  String get privacyCollectBody1 =>
      'قد نجمع الاسم، رقم الهاتف، العنوان، المدينة، بيانات الطلبات، السلة، المفضلة، بيانات الدفع أو إثبات الدفع عند الحاجة، رمز إشعارات الجهاز، وبيانات تقنية وسجلات أخطاء تساعدنا على تحسين الاستقرار.';

  @override
  String get privacyCollectBody2 =>
      'لا نطلب الموقع إلا عندما يضغط المستخدم على خيار استخدام موقعي لتعبئة العنوان.';

  @override
  String get privacyWhyTitle => 'لماذا نجمع البيانات';

  @override
  String get privacyWhyBody =>
      'نستخدم البيانات لإنشاء الحساب، إتمام الطلبات، تجهيز التوصيل، تقديم الدعم، إرسال إشعارات مرتبطة بالطلبات، تحسين الأداء، منع الأخطاء، وحماية الحساب.';

  @override
  String get privacyShareTitle => 'مشاركة البيانات';

  @override
  String get privacyShareBody =>
      'قد نشارك البيانات الضرورية فقط مع مزودي الخدمة مثل الدفع، التوصيل، الإشعارات، التحليلات، أو خدمات رصد الأخطاء، وذلك بقدر ما يلزم لتشغيل الطلب والخدمة.';

  @override
  String get privacyStorageTitle => 'التخزين والحماية';

  @override
  String get privacyStorageBody =>
      'نتعامل مع الجلسة عبر tokens آمنة، ولا نعرض كلمة المرور داخل التطبيق. نستخدم وسائل التخزين المتاحة في النظام لحماية بيانات الجلسة والبيانات الحساسة.';

  @override
  String get privacyRetentionTitle => 'مدة الاحتفاظ والحذف';

  @override
  String get privacyRetentionBody =>
      'نحتفظ بالبيانات للمدة اللازمة لتشغيل الحساب والطلبات والدعم والالتزامات القانونية. عند حذف الحساب، يتم حذف أو طلب حذف البيانات المرتبطة بالحساب حسب المتطلبات القانونية والطلبات الجارية.';

  @override
  String get privacyRightsTitle => 'حقوق المستخدم';

  @override
  String get privacyRightsBody =>
      'يمكن للمستخدم طلب تحديث بياناته، الاستفسار عن استخدامها، أو طلب حذف الحساب من داخل التطبيق عندما يكون ذلك مدعومًا من الخادم.';

  @override
  String get privacyContactTitle => 'التواصل مع المتجر';

  @override
  String get privacyContactBody =>
      'لأي استفسار عن الخصوصية أو البيانات، يمكن التواصل مع الدعم من داخل التطبيق أو عبر قنوات التواصل الرسمية للمتجر.';

  @override
  String get privacyFooter =>
      'نوضح هنا كيف يتعامل Lexi Mega Store مع بياناتك داخل التطبيق بطريقة مختصرة وواضحة.';

  @override
  String get invoiceTitle => 'الفاتورة';

  @override
  String get invoiceSharePdf => 'مشاركة PDF';

  @override
  String get invoiceDownloadPdf => 'تحميل PDF';

  @override
  String invoiceOrderTitle(Object number) {
    return 'فاتورة الطلب #$number';
  }

  @override
  String get invoicePaymentMethod => 'طريقة الدفع';

  @override
  String get invoiceBuyerData => 'بيانات المشتري';

  @override
  String get invoiceCourierData => 'بيانات المندوب';

  @override
  String get invoiceCourierName => 'اسم المندوب';

  @override
  String get invoiceCourierPhone => 'هاتف المندوب';

  @override
  String get invoiceItems => 'بنود الفاتورة';

  @override
  String invoiceItemsCount(Object count) {
    return '$count منتج';
  }

  @override
  String get invoiceNoItems => 'لا توجد بنود متاحة لهذه الفاتورة.';

  @override
  String invoiceQtyUnitPrice(Object qty, Object price) {
    return 'الكمية: $qty  •  سعر الوحدة: $price';
  }

  @override
  String get invoiceDiscount => 'الخصم';

  @override
  String get invoiceTax => 'الضريبة';

  @override
  String get invoiceFinalTotal => 'الإجمالي النهائي';

  @override
  String get invoiceVerifyTitle => 'التحقق من صحة الفاتورة';

  @override
  String get invoiceVerifyScan =>
      'يمكنك مسح رمز QR للتحقق من الفاتورة إلكترونياً.';

  @override
  String get invoiceQrNote =>
      'رمز QR مخصص للتحقق من الفاتورة.\nيمكنك فتح صفحة التحقق مباشرة من الزر أدناه.';

  @override
  String get invoiceOpenVerify => 'فتح صفحة التحقق';

  @override
  String get invoiceVerifyUnavailable =>
      'رابط التحقق غير متوفر لهذه الفاتورة حالياً.';

  @override
  String get invoiceSignatureNote =>
      'هذه الفاتورة من متجر Lexi Mega Store وهي لا تحتاج إلى توقيع لأنها موقعة إلكترونياً.';

  @override
  String get invoiceCannotDisplay => 'تعذر عرض الفاتورة داخل التطبيق.';

  @override
  String get invoiceOpenInBrowserHint => 'يمكنك فتح الفاتورة في المتصفح.';

  @override
  String get invoiceOpenInBrowser => 'فتح في المتصفح';

  @override
  String invoiceDownloadFailed(Object error) {
    return 'تعذر تحميل الفاتورة: $error';
  }

  @override
  String invoiceShareFailed(Object error) {
    return 'تعذرت مشاركة الفاتورة: $error';
  }

  @override
  String get invoiceInvalidLink => 'رابط غير صالح.';

  @override
  String get invoiceOpenLinkFailed => 'تعذر فتح الرابط.';

  @override
  String get lockPinSaveFailed => 'تعذر حفظ رمز PIN. حاول مجددًا.';

  @override
  String get lockBiometricEnableFailed => 'تعذر تفعيل البصمة.';

  @override
  String get lockConfirmPin => 'أكّد رمز PIN';

  @override
  String get lockCreatePin => 'أنشئ رمز PIN';

  @override
  String get lockReenterPin => 'أعد إدخال نفس الرمز للتأكيد.';

  @override
  String get lockEnter4Digits =>
      'أدخل رمزًا مكوّنًا من 4 أرقام لحماية التطبيق.';

  @override
  String get lockPinMismatch => 'الرمزان غير متطابقَين. أعد المحاولة.';

  @override
  String get lockRestartEntry => 'إعادة الإدخال من البداية';

  @override
  String get lockSkipNow => 'تخطي الآن';

  @override
  String get lockEnableBiometric => 'تفعيل البصمة';

  @override
  String get lockBiometricQuestion =>
      'هل تريد فتح التطبيق بالبصمة بدلًا من رمز PIN في كل مرة؟';

  @override
  String get commonLaterAlt => 'لاحقًا';

  @override
  String get orderStatusDeliveredUnpaid => 'تم التسليم - غير مسدد';

  @override
  String checkoutUnknownAction(String orderId) {
    return 'استلمنا طلبك رقم $orderId لكن هذا الإصدار لا يدعم خطوة الدفع التالية. راجع طلباتي أو حدّث التطبيق.';
  }

  @override
  String get checkoutPreviousUnresolved =>
      'لم يصلنا رد على محاولتك السابقة. راجع طلباتي أولاً، ثم اضغط مرة أخرى إن أردت إرسال طلب جديد.';

  @override
  String get categoryProducts => 'منتجات التصنيف';

  @override
  String get brandProducts => 'منتجات العلامة التجارية';

  @override
  String products(Object brandName) {
    return 'منتجات $brandName';
  }

  @override
  String get shamCash => 'شام كاش';

  @override
  String get typeTheOrderNumberHere => 'اكتب رقم الطلب هنا...';

  @override
  String get anUnexpectedErrorOccurredPleaseTry =>
      'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get unauthorizedAccess => 'غير مصرح بالوصول';

  @override
  String get noInternetConnection => 'لا يوجد اتصال بالإنترنت';

  @override
  String get theConnectionTimedOut => 'انتهت مهلة الاتصال';

  @override
  String get unknownError => 'خطأ غير معروف';

  @override
  String get invalidSecurityCertificate => 'شهادة الأمان غير صالحة';

  @override
  String get theRequestWasCancelled => 'تم إلغاء الطلب';

  @override
  String get aServerErrorOccurredPleaseTry => 'حدث خطأ بالخادم. حاول لاحقاً.';

  @override
  String get theServerJwtSetupIsIncorrect =>
      'إعداد JWT غير صحيح على السيرفر. تأكد من wp-config.php وتمرير Authorization header.';

  @override
  String get theConnectionWasRefusedByThe =>
      'تم رفض الاتصال من مزود الحماية. جرّب تبديل الشبكة أو تعطيل Private DNS.';

  @override
  String get youDoNotHavePermissionTo => 'ليس لديك صلاحية للوصول';

  @override
  String get resourceNotFound => 'المورد غير موجود';

  @override
  String get tooManyRequestsPleaseTryAgain =>
      'عدد كبير من الطلبات، حاول لاحقًا';

  @override
  String get confirmYourIdentityToOpenThe => 'يرجى تأكيد هويتك لفتح التطبيق';

  @override
  String get accountDeletionIsCurrentlyUnavailableOn =>
      'حذف الحساب غير متاح من الخادم حالياً. يرجى التواصل مع الدعم.';

  @override
  String get currentLocation => 'الموقع الحالي';

  @override
  String get pleaseTurnOnLocationServicesOn =>
      'يرجى تفعيل خدمات الموقع على جهازك.';

  @override
  String get locationPermissionIsPermanentlyDeniedOpen =>
      'تم رفض صلاحية الموقع بشكل دائم. افتح الإعدادات.';

  @override
  String get locationPermissionWasDenied => 'تم رفض صلاحية الموقع.';

  @override
  String get timedOutWhileGettingYourGps =>
      'انتهت المهلة أثناء تحديد موقعك عبر GPS.';

  @override
  String get couldNotReadYourCurrentLocation => 'تعذر قراءة موقعك الحالي الآن.';

  @override
  String currentLocation2(Object lat, Object lng) {
    return 'الموقع الحالي ($lat, $lng)';
  }

  @override
  String get youMustSignInToDelete => 'يلزم تسجيل الدخول لحذف الحساب.';

  @override
  String get notAvailable => 'غير متوفر';

  @override
  String get signInFailedNoTokenWas =>
      'فشل تسجيل الدخول: لم يتم استلام التوكن.';

  @override
  String get couldNotUploadTheImageRight => 'تعذر رفع الصورة حالياً.';

  @override
  String get couldNotCompleteTheRequest => 'تعذر تنفيذ الطلب.';

  @override
  String get theBrowserCouldNotReachThe =>
      'تعذر الاتصال بالخادم من المتصفح. تحقق من إعدادات CORS.';

  @override
  String get shopByBrand => 'تصفح بالعلامة التجارية';

  @override
  String get couldNotReadTheCouponData =>
      'تعذر قراءة بيانات كود الحسم من الخادم.';

  @override
  String get couldNotApplyTheCouponRight => 'تعذر تطبيق كود الحسم حالياً.';

  @override
  String get couponAppliedSuccessfully => 'تم تطبيق كود الحسم بنجاح.';

  @override
  String get invalidCouponCode => 'كود الحسم غير صالح.';

  @override
  String get shopByCategory => 'تسوق حسب التصنيف';

  @override
  String get yourCartIsEmpty => 'السلة فارغة.';

  @override
  String get theOrderWasNotCreated => 'لم يتم إنشاء الطلب.';

  @override
  String get couldNotCompleteTheOrderPlease =>
      'تعذر إتمام عملية الطلب. حاول مرة أخرى.';

  @override
  String get aServerErrorOccurredPleaseTry2 =>
      'حدث خطأ في الخادم. حاول مرة أخرى.';

  @override
  String get theInformationEnteredIsInvalidOr =>
      'البيانات المدخلة غير صحيحة أو ناقصة.';

  @override
  String get pleaseSignInAgain => 'يرجى تسجيل الدخول مجددًا.';

  @override
  String get details => 'البيانات';

  @override
  String get allProducts => 'كل المنتجات';

  @override
  String get sale => 'خصم';

  @override
  String get bestSellers => 'أفضل المبيعات';

  @override
  String get onlineExclusive => 'حصري أونلاين';

  @override
  String get weeklyDeals => 'العروض الأسبوعية';

  @override
  String get clearance => 'عروض التصفية';

  @override
  String get refurbished => 'منتجات مجددة';

  @override
  String get discoverOurTopPicks => 'اكتشف أفضل اختياراتنا';

  @override
  String get noProductsInThisTabRight => 'لا توجد منتجات في هذا التبويب حالياً';

  @override
  String get reject => 'رفض';

  @override
  String get accept => 'قبول';

  @override
  String get theInvoiceLinkIsNotAvailable => 'رابط الفاتورة غير متوفر.';

  @override
  String get failed => 'فاشل';

  @override
  String get invalidOrderId => 'معرف الطلب غير صالح.';

  @override
  String get unsupportedInvoiceFormat => 'صيغة الفاتورة غير مدعومة';

  @override
  String invoice(Object value) {
    return 'فاتورة $value';
  }

  @override
  String invoice2(Object value) {
    return 'فاتورة #$value';
  }

  @override
  String status(Object value) {
    return 'الحالة: $value';
  }

  @override
  String date(Object createdAt) {
    return 'التاريخ: $createdAt';
  }

  @override
  String total(Object value) {
    return 'الإجمالي: $value';
  }

  @override
  String get verifyInvoice => 'التحقق من الفاتورة';

  @override
  String get scanTheQrCodeToVerify => 'امسح رمز QR للتحقق';

  @override
  String get finalInvoice => 'فاتورة نهائية';

  @override
  String get proformaInvoice => 'فاتورة مبدئية';

  @override
  String get cashOnDelivery => 'عند الاستلام';

  @override
  String get notSpecified => 'غير محدد';

  @override
  String get carton => 'كارتونة';

  @override
  String pieces(Object value) {
    return ' ($value قطعة)';
  }

  @override
  String get piece => 'قطعة';

  @override
  String get incompleteShamCashOrders => 'طلبات شام كاش غير المكتملة';

  @override
  String orderNumber(Object value) {
    return 'رقم الطلب: #$value';
  }

  @override
  String amount(Object amountDisplay) {
    return 'المبلغ: $amountDisplay';
  }

  @override
  String get noIncompleteShamCashOrders => 'لا يوجد طلبات شام كاش غير مكتملة';

  @override
  String get allYourShamCashOrdersHave =>
      'جميع طلباتك المرفوعة عبر شام كاش تم إرفاق الإيصال بها.';

  @override
  String get pdfExportIsAvailableOnlyFor =>
      'تصدير PDF متاح فقط للطلبات المكتملة أو قيد المعالجة.';

  @override
  String get invoiceDetails => 'بيانات الفاتورة';

  @override
  String get orderNumber2 => 'رقم الطلب';

  @override
  String get status2 => 'الحالة';

  @override
  String get thereAreNoProductsInThis => 'لا توجد منتجات ضمن هذه الفاتورة.';

  @override
  String get orderedProducts => 'المنتجات المطلوبة';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get quantity => 'الكمية';

  @override
  String get totals => 'الإجماليات';

  @override
  String get finalTotal => 'الإجمالي النهائي:';

  @override
  String get thisInvoiceIsIssuedByLexi =>
      'هذه الفاتورة من متجر Lexi Mega Store وهي ليست بحاجة إلى توقيع لأنها موقعة إلكترونياً';

  @override
  String get couldNotSubmitTheReviewRight =>
      'تعذر إرسال التقييم حالياً. حاول لاحقاً.';

  @override
  String get option => 'خيار';

  @override
  String get toConfirmTypeTheWordAnd =>
      'للتأكيد، اكتب كلمة \"حذف\" ثم اضغط حذف الحساب. لن يتم تسجيل أي نجاح ما لم يؤكد الخادم العملية.';

  @override
  String get type => 'اكتب حذف';

  @override
  String welcome(Object value) {
    return 'مرحباً $value';
  }

  @override
  String get signInToSaveYourDetails =>
      'سجّل الدخول لحفظ بياناتك واستخدامها مباشرة عند إتمام الطلب.';

  @override
  String get youCanManageYourOrdersAnd =>
      'يمكنك إدارة طلباتك وبياناتك من هذه الصفحة.';

  @override
  String get youDoNotHavePermissionTo2 =>
      'ليست لديك صلاحية لإضافة عرض سريع. يرجى تسجيل الدخول كمدير.';

  @override
  String get couldNotReachTheServerCheck =>
      'تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً.';

  @override
  String get theServerConnectionTimedOutCheck =>
      'انتهت مهلة الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً.';

  @override
  String get couldNotSaveTheQuickOffer =>
      'تعذر حفظ العرض السريع. حاول مرة أخرى.';

  @override
  String get theSelectedProductDoesNotExist =>
      'المنتج المحدد غير موجود في المتجر.';

  @override
  String get invalidPriceTheOfferPriceMust =>
      'السعر المدخل غير صالح. تأكد من أن سعر العرض أقل من السعر الأصلي وأكبر من الصفر.';

  @override
  String get invalidDatesTheStartDateMust =>
      'التواريخ المدخلة غير صالحة. تأكد من أن تاريخ البدء قبل تاريخ الانتهاء.';

  @override
  String get couldNotCreateTheQuickOffer =>
      'تعذر إنشاء العرض السريع بسبب خطأ في الخادم. حاول مرة أخرى.';

  @override
  String get thereIsAConflictingOrDuplicate =>
      'يوجد عرض متعارض أو مكرر لهذا المنتج.';

  @override
  String get quickOfferNotFound => 'العرض السريع غير موجود.';

  @override
  String get aCancelledOfferCannotBeActivated => 'لا يمكن تفعيل عرض ملغي.';

  @override
  String get anExpiredOfferCannotBeActivated =>
      'لا يمكن تفعيل عرض منتهي الصلاحية.';

  @override
  String get noChangesWereMadeToThe => 'لم يتم إجراء أي تغييرات على العرض.';

  @override
  String get couldNotUpdateTheQuickOffer =>
      'تعذر تحديث العرض السريع. حاول مرة أخرى.';

  @override
  String get couldNotDeleteTheQuickOffer =>
      'تعذر حذف العرض السريع. حاول مرة أخرى.';

  @override
  String get unexpectedResponseFromTheServerPlease =>
      'استجابة غير متوقعة من الخادم. حاول مرة أخرى.';

  @override
  String get theOfferDataIsIncorrectCheck =>
      'بيانات العرض غير صحيحة. تحقق من السعر والتاريخ والمنتج.';

  @override
  String get theQuickOffersRouteIsNot =>
      'مسار العروض السريعة غير متاح على الخادم.';

  @override
  String get aServerErrorOccurredWhileSaving =>
      'حدث خطأ في الخادم أثناء حفظ العرض. يرجى مراجعة سجلات الخادم.';

  @override
  String get theSelectedProductIsInvalidChoose =>
      'المنتج المحدد غير صالح. يرجى اختيار منتج صحيح.';

  @override
  String get theProductNameCannotBeEmpty =>
      'اسم المنتج لا يمكن أن يكون فارغاً.';

  @override
  String get theOriginalPriceMustBeGreater =>
      'السعر الأصلي يجب أن يكون أكبر من الصفر.';

  @override
  String get theOfferPriceMustBeGreater =>
      'سعر العرض يجب أن يكون أكبر من الصفر.';

  @override
  String get theOfferPriceMustBeLower =>
      'سعر العرض يجب أن يكون أقل من السعر الأصلي.';

  @override
  String get theDiscountTypeMustBeFixed =>
      'نوع الخصم يجب أن يكون \"fixed\" أو \"percentage\".';

  @override
  String get theStartDateMustBeBefore =>
      'تاريخ البدء يجب أن يكون قبل تاريخ الانتهاء.';

  @override
  String get invalidStockRange => 'نطاق المخزون غير صالح.';

  @override
  String get h => 'س';

  @override
  String get m => 'د';

  @override
  String get freeShipping => 'الشحن المجاني';

  @override
  String addToGetFreeShipping(Object amount) {
    return 'أضف $amount لتحصل على شحن مجاني.';
  }

  @override
  String get greatYourOrderNowQualifiesFor =>
      'رائع! طلبك أصبح مؤهلاً للشحن المجاني.';

  @override
  String get couldNotLoadTheSupportInbox => 'تعذر جلب صندوق الدعم.';

  @override
  String get couldNotLoadTheTicketDetails => 'تعذر جلب تفاصيل التذكرة.';

  @override
  String get couldNotSendTheReply => 'تعذر إرسال الرد.';

  @override
  String get couldNotSaveTheNote => 'تعذر حفظ الملاحظة.';

  @override
  String get couldNotAssignTheStaffMember => 'تعذر تعيين الموظف.';

  @override
  String get couldNotUpdateTheTicket => 'تعذر تحديث التذكرة.';

  @override
  String get couldNotLoadTheSavedReplies => 'تعذر جلب الردود الجاهزة.';

  @override
  String get couldNotSaveTheSavedReplies => 'تعذر حفظ الردود الجاهزة.';

  @override
  String get couldNotLoadTheSupportStatistics => 'تعذر تحميل إحصائيات الدعم.';

  @override
  String get normal => 'عادي';

  @override
  String get general => 'عام';

  @override
  String get awaitingSupport => 'بانتظار الدعم';

  @override
  String get closed => 'مغلقة';

  @override
  String get open => 'مفتوحة';

  @override
  String product(Object productId) {
    return 'منتج #$productId';
  }

  @override
  String get couldNotLoadTheImage => 'تعذر تحميل الصورة';

  @override
  String get commonDeleteWord => 'حذف';

  @override
  String get guestCustomerName => 'عميلنا';

  @override
  String get invoiceProduct => 'المنتج';

  @override
  String get variationTypeLabel => 'نوع';

  @override
  String get colorWord => 'لون';
}
