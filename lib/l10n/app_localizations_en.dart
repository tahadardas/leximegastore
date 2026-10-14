// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lexi Mega Store';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeCategoriesTooltip => 'Categories';

  @override
  String get homeErrorTitle => 'Failed to load home page. Please try again.';

  @override
  String get homeEmptyStateTitle => 'No active sections available currently';

  @override
  String get homeHeaderTitle => 'Discover carefully selected products in every category';

  @override
  String get actionViewAll => 'View All';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionShare => 'Share';

  @override
  String productAddedToCart(String productName) {
    return '$productName added to cart';
  }

  @override
  String get currencySymbol => 'SYP';

  @override
  String get appProfileTitle => 'Profile';

  @override
  String get appWishlistTitle => 'Wishlist Store';

  @override
  String get appPaymentTitle => 'Payment';

  @override
  String get appCheckoutTitle => 'Checkout';

  @override
  String get appMyOrdersTitle => 'My Orders';

  @override
  String get loginWelcomeTitle => 'Welcome to Lexi Mega Store';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get loginBiometric => 'Sign in with biometrics';

  @override
  String get loginWithPasswordOption => 'Or sign in with password';

  @override
  String get loginEmailOrUsername => 'Email or username';

  @override
  String get loginPassword => 'Password';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginCreateAccount => 'Create new account';

  @override
  String get loginContinueAsGuest => 'Continue as guest';

  @override
  String get loginSuccess => 'Signed in successfully';

  @override
  String get loginPasswordFirst => 'Please sign in with password first.';

  @override
  String get loginBiometricUnavailable => 'Biometric authentication is unavailable on this device.';

  @override
  String get loginBiometricFailed => 'Biometric authentication failed. Please try again.';

  @override
  String get loginSessionExpired => 'Session expired. Please sign in with password.';

  @override
  String get loginFailedGeneric => 'Unable to sign in. Please try again.';

  @override
  String get registerAppBarTitle => 'Create Account';

  @override
  String get registerSectionTitle => 'Registration Details';

  @override
  String get registerCreateAccount => 'Create Account';

  @override
  String get registerHaveAccount => 'Already have an account? Sign in';

  @override
  String registerWelcomeMessage(Object name) {
    return '$name, your account has been created successfully.';
  }

  @override
  String get registerUseCurrentLocation => 'Use current location';

  @override
  String get registerAddressAutoFilled => 'Address filled from your current location.';

  @override
  String get registerAddressFetchFailed => 'Failed to fetch address from location.';

  @override
  String get registerFailedGeneric => 'Unable to create account. Please try again.';

  @override
  String get checkoutPrev => 'Previous';

  @override
  String get checkoutNext => 'Next';

  @override
  String get checkoutConfirmOrder => 'Confirm Order';

  @override
  String get checkoutLoadCartFailed => 'Unable to load cart.';

  @override
  String get checkoutCartEmpty => 'Cart is empty. Add products first.';

  @override
  String get checkoutGoToCart => 'Go to cart';

  @override
  String get checkoutLeaveTitle => 'Leave checkout page?';

  @override
  String get checkoutLeaveBody => 'You have unsaved data. Return to cart?';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get checkoutLeaveAction => 'Leave';

  @override
  String get ordersLoadFailed => 'Unable to load orders right now. Please try again.';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptyDesc => 'Your orders will appear here once you complete checkout.';

  @override
  String get ordersStartShopping => 'Start shopping';

  @override
  String ordersNumberPrefix(Object number) {
    return 'Order #$number';
  }

  @override
  String ordersTotalLabel(Object total) {
    return 'Total: $total';
  }

  @override
  String ordersItemsCountLabel(Object count) {
    return 'Items: $count';
  }

  @override
  String get wishlistLoadFailed => 'Unable to load wishlist';

  @override
  String get wishlistEmptyTitle => 'Wishlist is empty';

  @override
  String get wishlistBrowseProducts => 'Browse products';

  @override
  String get profileActionsTitle => 'Account Actions';

  @override
  String get profileSettingsTitle => 'Settings';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageChoose => 'Choose app language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileSupportTooltip => 'Support';

  @override
  String get homeCategoriesTitle => 'Categories';

  @override
  String get homeCategoriesLoadFailed => 'Unable to load categories right now.';

  @override
  String get homeNoProductsNow => 'No products available currently.';

  @override
  String get homeNoActiveCategories => 'No active categories currently.';

  @override
  String get homeSearchHint => 'Search for products...';

  @override
  String get paymentInfoIntro => 'Payment method is selected during checkout.';

  @override
  String get paymentInfoSteps => 'Go back to cart then tap \"Checkout\" to continue.';

  @override
  String get paymentGoToCart => 'Go to cart';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get exitConfirmTitle => 'Exit app';

  @override
  String get exitConfirmBody => 'Do you want to exit the app?';

  @override
  String get navDeals => 'Deals';

  @override
  String get navCart => 'Cart';

  @override
  String get drawerIncompletePayments => 'Incomplete Sham Cash payments';

  @override
  String get drawerTrackOrder => 'Track order';

  @override
  String get drawerLogin => 'Sign in';

  @override
  String get drawerLegal => 'Terms of use and privacy policy';

  @override
  String get drawerAdminDashboard => 'Admin dashboard';

  @override
  String get drawerAdminAccess => 'Administrator access';

  @override
  String get drawerCourierDashboard => 'Courier dashboard';

  @override
  String get drawerCourierSubtitle => 'Delivery orders and availability';

  @override
  String get drawerLogout => 'Sign out';

  @override
  String get drawerGuestWelcome => 'Welcome, valued guest';

  @override
  String drawerUserWelcome(Object name) {
    return 'Welcome, $name';
  }

  @override
  String get categoriesIntro => 'Browse the main categories, then use the arrow to open subcategories.';

  @override
  String get categoriesMain => 'Main categories';

  @override
  String get categoriesNoChildren => 'No subcategories are available right now.';

  @override
  String get categoriesEmpty => 'No categories are available right now';

  @override
  String get homeFeaturedProducts => 'Featured products';

  @override
  String get homeSuggestedProducts => 'Suggested products';

  @override
  String get homeSavingsDeals => 'Best savings deals';

  @override
  String get homeTrendingNow => 'Trending now';

  @override
  String get homeNewArrivals => 'New arrivals';

  @override
  String get homeAllProducts => 'All products';

  @override
  String get homeProductsLoadFailed => 'Unable to load products.';

  @override
  String get homeLoadMoreFailed => 'Unable to load more. Try again';

  @override
  String get homeNoMoreProducts => 'No more products';

  @override
  String get homeTryAgain => 'Please try again.';

  @override
  String get homeLoginToComment => 'Please sign in to add a comment';

  @override
  String get homeFeaturedOffers => 'Featured offers';

  @override
  String get homeShopFeatured => 'Shop our featured products';

  @override
  String homeFromBrand(Object brand) {
    return 'From $brand';
  }

  @override
  String get homeOfferBadge => 'Offer';

  @override
  String get homeFeaturedBadge => 'Featured';

  @override
  String get homeDiscountBadge => 'Discount';

  @override
  String get homeMenuTooltip => 'Menu';

  @override
  String get productsNoMatches => 'No matching products';

  @override
  String get productsTryDifferentSearch => 'Try different terms or search for something else.';

  @override
  String get productsSortBest => 'Best';

  @override
  String get productsSortNewest => 'Newest';

  @override
  String get productsSortPriceLow => 'Price: low to high';

  @override
  String get productsSortPriceHigh => 'Price: high to low';

  @override
  String get productsSortTopRated => 'Top rated';

  @override
  String get productsSortTrending => 'Trending now';

  @override
  String get productsSortFlashDeals => 'Flash deals';

  @override
  String get productsSortAllDeals => 'All deals';

  @override
  String productsCount(Object count) {
    return '$count products';
  }

  @override
  String get productsLoading => 'Loading products...';

  @override
  String get productsSearchWithin => 'Search products';

  @override
  String get productsLoadFailed => 'Unable to load products right now.';

  @override
  String get productsLoginToComment => 'Sign in first to add a comment';

  @override
  String productsDiscountPercent(Object percent) {
    return '$percent% off';
  }

  @override
  String get productsLoadMoreFailed => 'Unable to load more. Try again';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsUpdating => 'Updating...';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsMineTab => 'My notifications';

  @override
  String get notificationsAdminTab => 'Admin notifications';

  @override
  String get notificationsPermissionTitle => 'Enable notifications';

  @override
  String get notificationsPermissionBody => 'Notifications keep you updated about orders and delivery status in real time.';

  @override
  String get notificationsLater => 'Later';

  @override
  String get notificationsContinue => 'Continue';

  @override
  String get notificationsLoadFailed => 'Unable to load notifications.';

  @override
  String get notificationsApproved => 'Order approved successfully.';

  @override
  String get notificationsRejected => 'Order rejected.';

  @override
  String get notificationsUnexpectedError => 'Unexpected error.';

  @override
  String get notificationsDecisionFailed => 'The action could not be completed. Please try again.';

  @override
  String get notificationsDecisionNoProof => 'A ShamCash order cannot be approved before a payment receipt is uploaded.';

  @override
  String get notificationsDecisionUnauthorized => 'Your admin session has expired. Please sign in again.';

  @override
  String get notificationsDecisionValidationFailed => 'The order could not be approved because its data is incomplete or inconsistent.';

  @override
  String get notificationsDecisionServerUnavailable => 'The order service is currently unavailable. Please try again later.';

  @override
  String get notificationsDecisionInvalidOrder => 'The order number is invalid.';

  @override
  String get notificationsEmpty => 'No notifications yet.';

  @override
  String get notificationsAdminEmpty => 'No admin notifications yet.';

  @override
  String get notificationsCachedHint => 'Showing cached notifications. Pull down to refresh.';
}
