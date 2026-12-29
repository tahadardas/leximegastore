import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @switchToLightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get switchToLightMode;

  /// No description provided for @switchToDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get switchToDarkMode;

  /// No description provided for @contactOnWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Chat with us on WhatsApp'**
  String get contactOnWhatsapp;

  /// Application title shown by the operating system
  ///
  /// In en, this message translates to:
  /// **'Lexi Mega Store'**
  String get appTitle;

  /// Title of the Home Page
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// Tooltip for the categories icon in the app bar
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get homeCategoriesTooltip;

  /// Error message when home page fails to load
  ///
  /// In en, this message translates to:
  /// **'Failed to load home page. Please try again.'**
  String get homeErrorTitle;

  /// Text displayed when there are no home sections
  ///
  /// In en, this message translates to:
  /// **'No active sections available currently'**
  String get homeEmptyStateTitle;

  /// Header text on the home page banner
  ///
  /// In en, this message translates to:
  /// **'Discover carefully selected products in every category'**
  String get homeHeaderTitle;

  /// Button text to view all items in a section
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get actionViewAll;

  /// Button text to add a product to cart
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// Tooltip for share button
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// Message shown when a product is added to cart
  ///
  /// In en, this message translates to:
  /// **'{productName} added to cart'**
  String productAddedToCart(String productName);

  /// Currency symbol appended to prices
  ///
  /// In en, this message translates to:
  /// **'SYP'**
  String get currencySymbol;

  /// No description provided for @appProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get appProfileTitle;

  /// No description provided for @appWishlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Wishlist Store'**
  String get appWishlistTitle;

  /// No description provided for @appPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get appPaymentTitle;

  /// No description provided for @appCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get appCheckoutTitle;

  /// No description provided for @appMyOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get appMyOrdersTitle;

  /// No description provided for @loginWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Lexi Mega Store'**
  String get loginWelcomeTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get loginSubtitle;

  /// No description provided for @loginBiometric.
  ///
  /// In en, this message translates to:
  /// **'Sign in with biometrics'**
  String get loginBiometric;

  /// No description provided for @loginWithPasswordOption.
  ///
  /// In en, this message translates to:
  /// **'Or sign in with password'**
  String get loginWithPasswordOption;

  /// No description provided for @loginEmailOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Email or username'**
  String get loginEmailOrUsername;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create new account'**
  String get loginCreateAccount;

  /// No description provided for @loginContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get loginContinueAsGuest;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed in successfully'**
  String get loginSuccess;

  /// No description provided for @loginPasswordFirst.
  ///
  /// In en, this message translates to:
  /// **'Please sign in with password first.'**
  String get loginPasswordFirst;

  /// No description provided for @loginBiometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication is unavailable on this device.'**
  String get loginBiometricUnavailable;

  /// No description provided for @loginBiometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication failed. Please try again.'**
  String get loginBiometricFailed;

  /// No description provided for @loginSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in with password.'**
  String get loginSessionExpired;

  /// No description provided for @loginFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign in. Please try again.'**
  String get loginFailedGeneric;

  /// No description provided for @registerAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerAppBarTitle;

  /// No description provided for @registerSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration Details'**
  String get registerSectionTitle;

  /// No description provided for @registerCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerCreateAccount;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get registerHaveAccount;

  /// No description provided for @registerWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}, your account has been created successfully.'**
  String registerWelcomeMessage(Object name);

  /// No description provided for @registerUseCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get registerUseCurrentLocation;

  /// No description provided for @registerAddressAutoFilled.
  ///
  /// In en, this message translates to:
  /// **'Address filled from your current location.'**
  String get registerAddressAutoFilled;

  /// No description provided for @registerAddressFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch address from location.'**
  String get registerAddressFetchFailed;

  /// No description provided for @registerFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Unable to create account. Please try again.'**
  String get registerFailedGeneric;

  /// No description provided for @checkoutPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get checkoutPrev;

  /// No description provided for @checkoutNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get checkoutNext;

  /// No description provided for @checkoutConfirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order'**
  String get checkoutConfirmOrder;

  /// No description provided for @checkoutLoadCartFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load cart.'**
  String get checkoutLoadCartFailed;

  /// No description provided for @checkoutCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty. Add products first.'**
  String get checkoutCartEmpty;

  /// No description provided for @checkoutGoToCart.
  ///
  /// In en, this message translates to:
  /// **'Go to cart'**
  String get checkoutGoToCart;

  /// No description provided for @checkoutLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave checkout page?'**
  String get checkoutLeaveTitle;

  /// No description provided for @checkoutLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved data. Return to cart?'**
  String get checkoutLeaveBody;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @checkoutLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get checkoutLeaveAction;

  /// No description provided for @ordersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load orders right now. Please try again.'**
  String get ordersLoadFailed;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Your orders will appear here once you complete checkout.'**
  String get ordersEmptyDesc;

  /// No description provided for @ordersStartShopping.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get ordersStartShopping;

  /// No description provided for @ordersNumberPrefix.
  ///
  /// In en, this message translates to:
  /// **'Order #{number}'**
  String ordersNumberPrefix(Object number);

  /// No description provided for @ordersTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}'**
  String ordersTotalLabel(Object total);

  /// No description provided for @ordersItemsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Items: {count}'**
  String ordersItemsCountLabel(Object count);

  /// No description provided for @wishlistLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load wishlist'**
  String get wishlistLoadFailed;

  /// No description provided for @wishlistEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Wishlist is empty'**
  String get wishlistEmptyTitle;

  /// No description provided for @wishlistBrowseProducts.
  ///
  /// In en, this message translates to:
  /// **'Browse products'**
  String get wishlistBrowseProducts;

  /// No description provided for @profileActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Actions'**
  String get profileActionsTitle;

  /// No description provided for @profileSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettingsTitle;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose app language'**
  String get languageChoose;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @profileSupportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupportTooltip;

  /// No description provided for @homeCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get homeCategoriesTitle;

  /// No description provided for @homeCategoriesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load categories right now.'**
  String get homeCategoriesLoadFailed;

  /// No description provided for @homeNoProductsNow.
  ///
  /// In en, this message translates to:
  /// **'No products available currently.'**
  String get homeNoProductsNow;

  /// No description provided for @homeNoActiveCategories.
  ///
  /// In en, this message translates to:
  /// **'No active categories currently.'**
  String get homeNoActiveCategories;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for products...'**
  String get homeSearchHint;

  /// No description provided for @paymentInfoIntro.
  ///
  /// In en, this message translates to:
  /// **'Payment method is selected during checkout.'**
  String get paymentInfoIntro;

  /// No description provided for @paymentInfoSteps.
  ///
  /// In en, this message translates to:
  /// **'Go back to cart then tap \"Checkout\" to continue.'**
  String get paymentInfoSteps;

  /// No description provided for @paymentGoToCart.
  ///
  /// In en, this message translates to:
  /// **'Go to cart'**
  String get paymentGoToCart;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @exitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit app'**
  String get exitConfirmTitle;

  /// No description provided for @exitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Do you want to exit the app?'**
  String get exitConfirmBody;

  /// No description provided for @navDeals.
  ///
  /// In en, this message translates to:
  /// **'Deals'**
  String get navDeals;

  /// No description provided for @navCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get navCart;

  /// No description provided for @drawerIncompletePayments.
  ///
  /// In en, this message translates to:
  /// **'Incomplete Sham Cash payments'**
  String get drawerIncompletePayments;

  /// No description provided for @drawerTrackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get drawerTrackOrder;

  /// No description provided for @drawerLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get drawerLogin;

  /// No description provided for @drawerLegal.
  ///
  /// In en, this message translates to:
  /// **'Terms of use and privacy policy'**
  String get drawerLegal;

  /// No description provided for @drawerAdminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin dashboard'**
  String get drawerAdminDashboard;

  /// No description provided for @drawerAdminAccess.
  ///
  /// In en, this message translates to:
  /// **'Administrator access'**
  String get drawerAdminAccess;

  /// No description provided for @drawerCourierDashboard.
  ///
  /// In en, this message translates to:
  /// **'Courier dashboard'**
  String get drawerCourierDashboard;

  /// No description provided for @drawerCourierSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery orders and availability'**
  String get drawerCourierSubtitle;

  /// No description provided for @drawerLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get drawerLogout;

  /// No description provided for @drawerGuestWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, valued guest'**
  String get drawerGuestWelcome;

  /// No description provided for @drawerUserWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String drawerUserWelcome(Object name);

  /// No description provided for @categoriesIntro.
  ///
  /// In en, this message translates to:
  /// **'Browse the main categories, then use the arrow to open subcategories.'**
  String get categoriesIntro;

  /// No description provided for @categoriesMain.
  ///
  /// In en, this message translates to:
  /// **'Main categories'**
  String get categoriesMain;

  /// No description provided for @categoriesNoChildren.
  ///
  /// In en, this message translates to:
  /// **'No subcategories are available right now.'**
  String get categoriesNoChildren;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories are available right now'**
  String get categoriesEmpty;

  /// No description provided for @homeFeaturedProducts.
  ///
  /// In en, this message translates to:
  /// **'Featured products'**
  String get homeFeaturedProducts;

  /// No description provided for @homeSuggestedProducts.
  ///
  /// In en, this message translates to:
  /// **'Suggested products'**
  String get homeSuggestedProducts;

  /// No description provided for @homeSavingsDeals.
  ///
  /// In en, this message translates to:
  /// **'Best savings deals'**
  String get homeSavingsDeals;

  /// No description provided for @homeTrendingNow.
  ///
  /// In en, this message translates to:
  /// **'Trending now'**
  String get homeTrendingNow;

  /// No description provided for @homeNewArrivals.
  ///
  /// In en, this message translates to:
  /// **'New arrivals'**
  String get homeNewArrivals;

  /// No description provided for @homeAllProducts.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get homeAllProducts;

  /// No description provided for @homeProductsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load products.'**
  String get homeProductsLoadFailed;

  /// No description provided for @homeLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load more. Try again'**
  String get homeLoadMoreFailed;

  /// No description provided for @homeNoMoreProducts.
  ///
  /// In en, this message translates to:
  /// **'No more products'**
  String get homeNoMoreProducts;

  /// No description provided for @homeTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get homeTryAgain;

  /// No description provided for @homeLoginToComment.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to add a comment'**
  String get homeLoginToComment;

  /// No description provided for @homeFeaturedOffers.
  ///
  /// In en, this message translates to:
  /// **'Featured offers'**
  String get homeFeaturedOffers;

  /// No description provided for @homeShopFeatured.
  ///
  /// In en, this message translates to:
  /// **'Shop our featured products'**
  String get homeShopFeatured;

  /// No description provided for @homeFromBrand.
  ///
  /// In en, this message translates to:
  /// **'From {brand}'**
  String homeFromBrand(Object brand);

  /// No description provided for @homeOfferBadge.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get homeOfferBadge;

  /// No description provided for @homeFeaturedBadge.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get homeFeaturedBadge;

  /// No description provided for @homeDiscountBadge.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get homeDiscountBadge;

  /// No description provided for @homeMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get homeMenuTooltip;

  /// No description provided for @productsNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching products'**
  String get productsNoMatches;

  /// No description provided for @productsTryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try different terms or search for something else.'**
  String get productsTryDifferentSearch;

  /// No description provided for @productsSortBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get productsSortBest;

  /// No description provided for @productsSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get productsSortNewest;

  /// No description provided for @productsSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get productsSortPriceLow;

  /// No description provided for @productsSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get productsSortPriceHigh;

  /// No description provided for @productsSortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get productsSortTopRated;

  /// No description provided for @productsSortTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending now'**
  String get productsSortTrending;

  /// No description provided for @productsSortFlashDeals.
  ///
  /// In en, this message translates to:
  /// **'Flash deals'**
  String get productsSortFlashDeals;

  /// No description provided for @productsSortAllDeals.
  ///
  /// In en, this message translates to:
  /// **'All deals'**
  String get productsSortAllDeals;

  /// No description provided for @productsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String productsCount(Object count);

  /// No description provided for @productsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading products...'**
  String get productsLoading;

  /// No description provided for @productsSearchWithin.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get productsSearchWithin;

  /// No description provided for @productsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load products right now.'**
  String get productsLoadFailed;

  /// No description provided for @productsLoginToComment.
  ///
  /// In en, this message translates to:
  /// **'Sign in first to add a comment'**
  String get productsLoginToComment;

  /// No description provided for @productsDiscountPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String productsDiscountPercent(Object percent);

  /// No description provided for @productsLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load more. Try again'**
  String get productsLoadMoreFailed;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get notificationsUpdating;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsMineTab.
  ///
  /// In en, this message translates to:
  /// **'My notifications'**
  String get notificationsMineTab;

  /// No description provided for @notificationsAdminTab.
  ///
  /// In en, this message translates to:
  /// **'Admin notifications'**
  String get notificationsAdminTab;

  /// No description provided for @notificationsPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationsPermissionTitle;

  /// No description provided for @notificationsPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications keep you updated about orders and delivery status in real time.'**
  String get notificationsPermissionBody;

  /// No description provided for @notificationsLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get notificationsLater;

  /// No description provided for @notificationsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get notificationsContinue;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load notifications.'**
  String get notificationsLoadFailed;

  /// No description provided for @notificationsApproved.
  ///
  /// In en, this message translates to:
  /// **'Order approved successfully.'**
  String get notificationsApproved;

  /// No description provided for @notificationsRejected.
  ///
  /// In en, this message translates to:
  /// **'Order rejected.'**
  String get notificationsRejected;

  /// No description provided for @notificationsUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error.'**
  String get notificationsUnexpectedError;

  /// No description provided for @notificationsDecisionFailed.
  ///
  /// In en, this message translates to:
  /// **'The action could not be completed. Please try again.'**
  String get notificationsDecisionFailed;

  /// No description provided for @notificationsDecisionNoProof.
  ///
  /// In en, this message translates to:
  /// **'A ShamCash order cannot be approved before a payment receipt is uploaded.'**
  String get notificationsDecisionNoProof;

  /// No description provided for @notificationsDecisionUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your admin session has expired. Please sign in again.'**
  String get notificationsDecisionUnauthorized;

  /// No description provided for @notificationsDecisionValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'The order could not be approved because its data is incomplete or inconsistent.'**
  String get notificationsDecisionValidationFailed;

  /// No description provided for @notificationsDecisionServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The order service is currently unavailable. Please try again later.'**
  String get notificationsDecisionServerUnavailable;

  /// No description provided for @notificationsDecisionInvalidOrder.
  ///
  /// In en, this message translates to:
  /// **'The order number is invalid.'**
  String get notificationsDecisionInvalidOrder;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsAdminEmpty.
  ///
  /// In en, this message translates to:
  /// **'No admin notifications yet.'**
  String get notificationsAdminEmpty;

  /// No description provided for @notificationsCachedHint.
  ///
  /// In en, this message translates to:
  /// **'Showing cached notifications. Pull down to refresh.'**
  String get notificationsCachedHint;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping cart'**
  String get cartTitle;

  /// No description provided for @cartClearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear cart'**
  String get cartClearAction;

  /// No description provided for @cartLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the cart right now. Please try again.'**
  String get cartLoadError;

  /// No description provided for @cartClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to remove all products from the cart?'**
  String get cartClearConfirm;

  /// No description provided for @cartClearConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get cartClearConfirmAction;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start shopping and add the products you like.'**
  String get cartEmptySubtitle;

  /// No description provided for @cartStartShopping.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get cartStartShopping;

  /// No description provided for @cartItemRemoved.
  ///
  /// In en, this message translates to:
  /// **'Product removed from the cart'**
  String get cartItemRemoved;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @cartSubtotalItems.
  ///
  /// In en, this message translates to:
  /// **'Subtotal ({count} items)'**
  String cartSubtotalItems(Object count);

  /// No description provided for @cartDiscountValue.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get cartDiscountValue;

  /// No description provided for @commonShipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get commonShipping;

  /// No description provided for @cartShippingAtCheckout.
  ///
  /// In en, this message translates to:
  /// **'Calculated at checkout'**
  String get cartShippingAtCheckout;

  /// No description provided for @commonTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @cartCheckout.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get cartCheckout;

  /// No description provided for @cartCouponApplied.
  ///
  /// In en, this message translates to:
  /// **'Coupon code: {code}'**
  String cartCouponApplied(Object code);

  /// No description provided for @cartCouponRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove coupon'**
  String get cartCouponRemove;

  /// No description provided for @cartCouponHint.
  ///
  /// In en, this message translates to:
  /// **'Enter coupon code'**
  String get cartCouponHint;

  /// No description provided for @cartCouponSuccess.
  ///
  /// In en, this message translates to:
  /// **'Coupon applied successfully!'**
  String get cartCouponSuccess;

  /// No description provided for @cartCouponError.
  ///
  /// In en, this message translates to:
  /// **'Could not apply the coupon right now. Please try again.'**
  String get cartCouponError;

  /// No description provided for @commonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// No description provided for @checkoutSelectCityFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a shipping city first.'**
  String get checkoutSelectCityFirst;

  /// No description provided for @checkoutInvalidCityId.
  ///
  /// In en, this message translates to:
  /// **'Invalid shipping city.'**
  String get checkoutInvalidCityId;

  /// No description provided for @checkoutLocationSet.
  ///
  /// In en, this message translates to:
  /// **'Delivery location detected. You can edit the address fields manually.'**
  String get checkoutLocationSet;

  /// No description provided for @checkoutLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not detect your current location. Please enter the address manually.'**
  String get checkoutLocationFailed;

  /// No description provided for @checkoutLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get checkoutLocationUnavailable;

  /// No description provided for @checkoutLocationBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission blocked'**
  String get checkoutLocationBlockedTitle;

  /// No description provided for @checkoutLocationBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Location permission was permanently denied. You can continue manually or open settings.'**
  String get checkoutLocationBlockedBody;

  /// No description provided for @checkoutOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get checkoutOpenSettings;

  /// No description provided for @checkoutLocationServicesOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Location services are off'**
  String get checkoutLocationServicesOffTitle;

  /// No description provided for @checkoutLocationServicesOffBody.
  ///
  /// In en, this message translates to:
  /// **'Please enable location services to use GPS address detection. You can also enter the address manually.'**
  String get checkoutLocationServicesOffBody;

  /// No description provided for @checkoutEnableGps.
  ///
  /// In en, this message translates to:
  /// **'Enable GPS'**
  String get checkoutEnableGps;

  /// No description provided for @checkoutLocationDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get checkoutLocationDeniedTitle;

  /// No description provided for @checkoutLocationDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'We use your location to speed up delivery. You can grant permission or continue entering the address manually.'**
  String get checkoutLocationDeniedBody;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get commonFieldRequired;

  /// No description provided for @checkoutStepReviewCart.
  ///
  /// In en, this message translates to:
  /// **'1) Review cart'**
  String get checkoutStepReviewCart;

  /// No description provided for @checkoutQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {qty}'**
  String checkoutQuantity(Object qty);

  /// No description provided for @checkoutSubtotalLine.
  ///
  /// In en, this message translates to:
  /// **'Subtotal: {amount}'**
  String checkoutSubtotalLine(Object amount);

  /// No description provided for @checkoutStepCity.
  ///
  /// In en, this message translates to:
  /// **'2) Select city'**
  String get checkoutStepCity;

  /// No description provided for @checkoutCitiesError.
  ///
  /// In en, this message translates to:
  /// **'Could not load cities.'**
  String get checkoutCitiesError;

  /// No description provided for @checkoutNoCities.
  ///
  /// In en, this message translates to:
  /// **'No cities available right now.'**
  String get checkoutNoCities;

  /// No description provided for @checkoutShippingCity.
  ///
  /// In en, this message translates to:
  /// **'Shipping city'**
  String get checkoutShippingCity;

  /// No description provided for @checkoutShippingCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping cost: '**
  String get checkoutShippingCostLabel;

  /// No description provided for @checkoutStepRecipient.
  ///
  /// In en, this message translates to:
  /// **'3) Recipient details'**
  String get checkoutStepRecipient;

  /// No description provided for @checkoutDeliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Delivery location'**
  String get checkoutDeliveryLocation;

  /// No description provided for @checkoutLocationHint.
  ///
  /// In en, this message translates to:
  /// **'We use your location to speed up delivery.'**
  String get checkoutLocationHint;

  /// No description provided for @checkoutFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get checkoutFirstName;

  /// No description provided for @checkoutLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get checkoutLastName;

  /// No description provided for @checkoutPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get checkoutPhone;

  /// No description provided for @checkoutPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get checkoutPhoneRequired;

  /// No description provided for @checkoutPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get checkoutPhoneInvalid;

  /// No description provided for @checkoutStreet.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get checkoutStreet;

  /// No description provided for @checkoutAddressDetails.
  ///
  /// In en, this message translates to:
  /// **'Address details (optional)'**
  String get checkoutAddressDetails;

  /// No description provided for @checkoutDistrict.
  ///
  /// In en, this message translates to:
  /// **'District / area (optional)'**
  String get checkoutDistrict;

  /// No description provided for @checkoutBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building / landmark (optional)'**
  String get checkoutBuilding;

  /// No description provided for @checkoutPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal code (optional)'**
  String get checkoutPostalCode;

  /// No description provided for @checkoutDeliveryNotes.
  ///
  /// In en, this message translates to:
  /// **'Delivery notes (optional)'**
  String get checkoutDeliveryNotes;

  /// No description provided for @checkoutStepPayment.
  ///
  /// In en, this message translates to:
  /// **'4) Payment method'**
  String get checkoutStepPayment;

  /// No description provided for @checkoutCod.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get checkoutCod;

  /// No description provided for @checkoutShamCash.
  ///
  /// In en, this message translates to:
  /// **'ShamCash'**
  String get checkoutShamCash;

  /// No description provided for @commonSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get commonSubtotal;

  /// No description provided for @orderSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Order placed successfully!'**
  String get orderSuccessTitle;

  /// No description provided for @orderSuccessNumber.
  ///
  /// In en, this message translates to:
  /// **'Order number: #{id}'**
  String orderSuccessNumber(Object id);

  /// No description provided for @orderSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your order will be delivered soon.\nCash on delivery.'**
  String get orderSuccessBody;

  /// No description provided for @orderTrack.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get orderTrack;

  /// No description provided for @orderReceipt.
  ///
  /// In en, this message translates to:
  /// **'Order receipt'**
  String get orderReceipt;

  /// No description provided for @commonBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get commonBackHome;

  /// No description provided for @myOrdersRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh orders now. Showing the last available version.'**
  String get myOrdersRefreshFailed;

  /// No description provided for @orderStatusAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment verification'**
  String get orderStatusAwaitingPayment;

  /// No description provided for @orderStatusAwaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Awaiting verification'**
  String get orderStatusAwaitingVerification;

  /// No description provided for @orderStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get orderStatusProcessing;

  /// No description provided for @orderStatusShipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get orderStatusShipped;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderStatusCompleted;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @orderStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get orderStatusFailed;

  /// No description provided for @orderStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get orderStatusRefunded;

  /// No description provided for @checkoutGpsCoordinates.
  ///
  /// In en, this message translates to:
  /// **'GPS coordinates'**
  String get checkoutGpsCoordinates;

  /// No description provided for @productDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get productDetailsTitle;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @commonFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get commonFavorites;

  /// No description provided for @productLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load product details right now.'**
  String get productLoadError;

  /// No description provided for @productDiscountPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String productDiscountPercent(Object percent);

  /// No description provided for @productRatingSummary.
  ///
  /// In en, this message translates to:
  /// **'{rating} ({count} reviews)'**
  String productRatingSummary(Object rating, Object count);

  /// No description provided for @productChooseVariant.
  ///
  /// In en, this message translates to:
  /// **'Choose product type'**
  String get productChooseVariant;

  /// No description provided for @productOptionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Product options are currently unavailable.'**
  String get productOptionsUnavailable;

  /// No description provided for @productOptionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load product options right now.'**
  String get productOptionsLoadError;

  /// No description provided for @productYouMayLike.
  ///
  /// In en, this message translates to:
  /// **'Products you may like'**
  String get productYouMayLike;

  /// No description provided for @productLoginToComment.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to add a comment'**
  String get productLoginToComment;

  /// No description provided for @productDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// No description provided for @productCustomerReviews.
  ///
  /// In en, this message translates to:
  /// **'Customer reviews'**
  String get productCustomerReviews;

  /// No description provided for @productAddReview.
  ///
  /// In en, this message translates to:
  /// **'Add your review'**
  String get productAddReview;

  /// No description provided for @productLoginToReview.
  ///
  /// In en, this message translates to:
  /// **'Sign in to review'**
  String get productLoginToReview;

  /// No description provided for @productNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get productNoReviews;

  /// No description provided for @productReviewsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load reviews right now.'**
  String get productReviewsLoadError;

  /// No description provided for @productSimilar.
  ///
  /// In en, this message translates to:
  /// **'Similar products'**
  String get productSimilar;

  /// No description provided for @productSimilarLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load similar products right now.'**
  String get productSimilarLoadError;

  /// No description provided for @productNoSimilar.
  ///
  /// In en, this message translates to:
  /// **'No similar products right now.'**
  String get productNoSimilar;

  /// No description provided for @productLoadingOptions.
  ///
  /// In en, this message translates to:
  /// **'Loading options'**
  String get productLoadingOptions;

  /// No description provided for @productOptionsLoadFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not load options'**
  String get productOptionsLoadFailedShort;

  /// No description provided for @productOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get productOutOfStock;

  /// No description provided for @productSelectType.
  ///
  /// In en, this message translates to:
  /// **'Select type'**
  String get productSelectType;

  /// No description provided for @productPriceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Price unavailable'**
  String get productPriceUnavailable;

  /// No description provided for @productAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get productAddToCart;

  /// No description provided for @productViewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get productViewCart;

  /// No description provided for @productSelectBeforeAdd.
  ///
  /// In en, this message translates to:
  /// **'Please select the required type or color before adding to cart.'**
  String get productSelectBeforeAdd;

  /// No description provided for @productOptionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This option is currently unavailable.'**
  String get productOptionUnavailable;

  /// No description provided for @productUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This product is currently unavailable.'**
  String get productUnavailable;

  /// No description provided for @productShareCopied.
  ///
  /// In en, this message translates to:
  /// **'Could not open the share sheet; the product link was copied instead.'**
  String get productShareCopied;

  /// No description provided for @productShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the product right now. Please try again.'**
  String get productShareFailed;

  /// No description provided for @loginRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in required'**
  String get loginRequiredTitle;

  /// No description provided for @productLoginToRateBody.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to add a review for this product.'**
  String get productLoginToRateBody;

  /// No description provided for @commonSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get commonSignIn;

  /// No description provided for @commonLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get commonLater;

  /// No description provided for @productReviewSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the review right now. Please try later.'**
  String get productReviewSubmitFailed;

  /// No description provided for @productReviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your review was submitted successfully.'**
  String get productReviewSubmitted;

  /// No description provided for @productAddNewReview.
  ///
  /// In en, this message translates to:
  /// **'Add a new review'**
  String get productAddNewReview;

  /// No description provided for @productWriteComment.
  ///
  /// In en, this message translates to:
  /// **'Write your comment about the product'**
  String get productWriteComment;

  /// No description provided for @productCommentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write a comment'**
  String get productCommentRequired;

  /// No description provided for @commonSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commonSend;

  /// No description provided for @productSave.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String productSave(Object amount);

  /// No description provided for @productDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get productDiscountLabel;

  /// No description provided for @productPriceMayChange.
  ///
  /// In en, this message translates to:
  /// **'Price is unavailable now and may change after choosing the product type or quantity.'**
  String get productPriceMayChange;

  /// No description provided for @productChooseAttribute.
  ///
  /// In en, this message translates to:
  /// **'Choose attribute'**
  String get productChooseAttribute;

  /// No description provided for @productChooseSuitableType.
  ///
  /// In en, this message translates to:
  /// **'Choose the suitable type'**
  String get productChooseSuitableType;

  /// No description provided for @trustSecurePayment.
  ///
  /// In en, this message translates to:
  /// **'100% secure payment'**
  String get trustSecurePayment;

  /// No description provided for @trustFreeShippingOver.
  ///
  /// In en, this message translates to:
  /// **'Free shipping over {amount}'**
  String trustFreeShippingOver(Object amount);

  /// No description provided for @trustFreeShippingQualified.
  ///
  /// In en, this message translates to:
  /// **'Great! You now qualify for free shipping.'**
  String get trustFreeShippingQualified;

  /// No description provided for @trustFreeShippingLeft.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more to get free shipping.'**
  String trustFreeShippingLeft(Object amount);

  /// No description provided for @orderDetailsTitleNumber.
  ///
  /// In en, this message translates to:
  /// **'Order details #{number}'**
  String orderDetailsTitleNumber(Object number);

  /// No description provided for @commonErrorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'An error occurred: {error}'**
  String commonErrorWithDetails(Object error);

  /// No description provided for @orderDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get orderDetailsTitle;

  /// No description provided for @orderInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid order number.'**
  String get orderInvalidNumber;

  /// No description provided for @orderDetailsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load order details: {error}'**
  String orderDetailsLoadError(Object error);

  /// No description provided for @orderShareTracking.
  ///
  /// In en, this message translates to:
  /// **'Share order tracking'**
  String get orderShareTracking;

  /// No description provided for @orderStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Order status'**
  String get orderStatusTitle;

  /// No description provided for @orderDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get orderDate;

  /// No description provided for @orderInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get orderInvoiceNumber;

  /// No description provided for @orderProductsCount.
  ///
  /// In en, this message translates to:
  /// **'Products ({count})'**
  String orderProductsCount(Object count);

  /// No description provided for @orderItemDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount: {amount}'**
  String orderItemDiscount(Object amount);

  /// No description provided for @orderShippingCost.
  ///
  /// In en, this message translates to:
  /// **'Shipping cost'**
  String get orderShippingCost;

  /// No description provided for @orderGrandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand total'**
  String get orderGrandTotal;

  /// No description provided for @orderConfirmReceived.
  ///
  /// In en, this message translates to:
  /// **'Order received successfully'**
  String get orderConfirmReceived;

  /// No description provided for @orderRejectReceipt.
  ///
  /// In en, this message translates to:
  /// **'Reject order receipt'**
  String get orderRejectReceipt;

  /// No description provided for @orderViewInvoice.
  ///
  /// In en, this message translates to:
  /// **'View e-invoice'**
  String get orderViewInvoice;

  /// No description provided for @orderExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get orderExportPdf;

  /// No description provided for @orderReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder these products'**
  String get orderReorder;

  /// No description provided for @orderReorderAdded.
  ///
  /// In en, this message translates to:
  /// **'All products were added to the cart'**
  String get orderReorderAdded;

  /// No description provided for @orderConfirmReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm receipt'**
  String get orderConfirmReceiptTitle;

  /// No description provided for @orderConfirmReceiptBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you received the order successfully?'**
  String get orderConfirmReceiptBody;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @orderReceiptConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order receipt confirmed'**
  String get orderReceiptConfirmed;

  /// No description provided for @orderRejectReasonPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please state the reason for rejecting the order (required):'**
  String get orderRejectReasonPrompt;

  /// No description provided for @orderRejectReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. damaged products, incomplete order...'**
  String get orderRejectReasonHint;

  /// No description provided for @orderRejectReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the rejection reason'**
  String get orderRejectReasonRequired;

  /// No description provided for @orderRejectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm rejection'**
  String get orderRejectConfirm;

  /// No description provided for @orderRejectRecorded.
  ///
  /// In en, this message translates to:
  /// **'Order rejection recorded'**
  String get orderRejectRecorded;

  /// No description provided for @orderExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the invoice: {error}'**
  String orderExportFailed(Object error);

  /// No description provided for @trackReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get trackReceived;

  /// No description provided for @trackConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get trackConfirmed;

  /// No description provided for @trackPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get trackPreparing;

  /// No description provided for @trackReadyToShip.
  ///
  /// In en, this message translates to:
  /// **'Ready to ship'**
  String get trackReadyToShip;

  /// No description provided for @trackOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get trackOutForDelivery;

  /// No description provided for @trackDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get trackDelivered;

  /// No description provided for @trackEnterOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter the order number.'**
  String get trackEnterOrderNumber;

  /// No description provided for @trackAccepted.
  ///
  /// In en, this message translates to:
  /// **'Your order was accepted and will be prepared.'**
  String get trackAccepted;

  /// No description provided for @trackRejected.
  ///
  /// In en, this message translates to:
  /// **'The order was rejected. Check the order details or contact support.'**
  String get trackRejected;

  /// No description provided for @trackNotFound.
  ///
  /// In en, this message translates to:
  /// **'Order not found.'**
  String get trackNotFound;

  /// No description provided for @trackTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try later.'**
  String get trackTooManyAttempts;

  /// No description provided for @trackRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh the order status right now.'**
  String get trackRefreshFailed;

  /// No description provided for @trackNoData.
  ///
  /// In en, this message translates to:
  /// **'No data to display.'**
  String get trackNoData;

  /// No description provided for @commonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No description provided for @trackOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order #{number}'**
  String trackOrderNumber(Object number);

  /// No description provided for @trackStages.
  ///
  /// In en, this message translates to:
  /// **'Order stages'**
  String get trackStages;

  /// No description provided for @trackInProgressNow.
  ///
  /// In en, this message translates to:
  /// **'In progress now'**
  String get trackInProgressNow;

  /// No description provided for @trackUpdateDetails.
  ///
  /// In en, this message translates to:
  /// **'Update details'**
  String get trackUpdateDetails;

  /// No description provided for @trackNoUpdates.
  ///
  /// In en, this message translates to:
  /// **'No updates yet.'**
  String get trackNoUpdates;

  /// No description provided for @trackMessages.
  ///
  /// In en, this message translates to:
  /// **'Order messages'**
  String get trackMessages;

  /// No description provided for @trackDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Delivery failed'**
  String get trackDeliveryFailed;

  /// No description provided for @trackReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get trackReturned;

  /// No description provided for @trackAcceptedShort.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get trackAcceptedShort;

  /// No description provided for @trackRejectedShort.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get trackRejectedShort;

  /// No description provided for @trackAwaitingDecision.
  ///
  /// In en, this message translates to:
  /// **'Awaiting decision'**
  String get trackAwaitingDecision;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @accountMyAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get accountMyAccount;

  /// No description provided for @accountManage.
  ///
  /// In en, this message translates to:
  /// **'Manage your account'**
  String get accountManage;

  /// No description provided for @accountSignInOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create a new account'**
  String get accountSignInOrCreate;

  /// No description provided for @authSignInFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Please try again.'**
  String get authSignInFailedRetry;

  /// No description provided for @authLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get authLastName;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get authPhoneInvalid;

  /// No description provided for @authAddressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get authAddressOptional;

  /// No description provided for @authCityOptional.
  ///
  /// In en, this message translates to:
  /// **'City (optional)'**
  String get authCityOptional;

  /// No description provided for @authPasswordMin6.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authPasswordMin6;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsMismatch;

  /// No description provided for @authRegisterFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account. Please try again.'**
  String get authRegisterFailedRetry;

  /// No description provided for @authAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get authAddress;

  /// No description provided for @authCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get authCity;

  /// No description provided for @authUserLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'User sign in'**
  String get authUserLoginTitle;

  /// No description provided for @authIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email, username or phone number'**
  String get authIdentifierLabel;

  /// No description provided for @authIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email or username'**
  String get authIdentifierRequired;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get authPasswordRequired;

  /// No description provided for @authNoAccountCreate.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Create a new one'**
  String get authNoAccountCreate;

  /// No description provided for @authSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed, please try again.'**
  String get authSignInFailed;

  /// No description provided for @authServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your network.'**
  String get authServerUnreachable;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get authEmailInvalid;

  /// No description provided for @authVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get authVerificationCode;

  /// No description provided for @authCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the verification code'**
  String get authCodeRequired;

  /// No description provided for @authCode6Digits.
  ///
  /// In en, this message translates to:
  /// **'The verification code has 6 digits'**
  String get authCode6Digits;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter the password'**
  String get authEnterPassword;

  /// No description provided for @authPleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm the password'**
  String get authPleaseConfirmPassword;

  /// No description provided for @authPasswordsMismatchPlural.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsMismatchPlural;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authEnterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code'**
  String get authEnterVerificationCode;

  /// No description provided for @authNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPasswordTitle;

  /// No description provided for @authForgotStep0.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a verification code'**
  String get authForgotStep0;

  /// No description provided for @authForgotStep1.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to your email'**
  String get authForgotStep1;

  /// No description provided for @authForgotStep2.
  ///
  /// In en, this message translates to:
  /// **'Enter your new password'**
  String get authForgotStep2;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get authSendCode;

  /// No description provided for @authVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get authVerify;

  /// No description provided for @authSetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get authSetPassword;

  /// No description provided for @authCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent to your email'**
  String get authCodeSent;

  /// No description provided for @authPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully. You can sign in now.'**
  String get authPasswordChanged;

  /// No description provided for @commonGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonGenericError;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get profileMyOrders;

  /// No description provided for @profileTrackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track an order'**
  String get profileTrackOrder;

  /// No description provided for @profileSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupport;

  /// No description provided for @profileUpdateData.
  ///
  /// In en, this message translates to:
  /// **'Update details'**
  String get profileUpdateData;

  /// No description provided for @profileUpdateDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your address, phone number and account details'**
  String get profileUpdateDataSubtitle;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently request account deletion from the server'**
  String get profileDeleteAccountSubtitle;

  /// No description provided for @profileSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use your saved details when ordering'**
  String get profileSignInSubtitle;

  /// No description provided for @profileRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register a new account if you don\'t have one'**
  String get profileRegisterSubtitle;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @profileSignOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'End the current session'**
  String get profileSignOutSubtitle;

  /// No description provided for @profileSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out.'**
  String get profileSignedOut;

  /// No description provided for @profileDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'Deleting the account is permanent and may result in losing account data and related orders. Deletion cannot be done locally only and must be confirmed by the server.'**
  String get profileDeleteWarning;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @profileAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted and signed out.'**
  String get profileAccountDeleted;

  /// No description provided for @profileDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account right now. Try later or contact support.'**
  String get profileDeleteFailed;

  /// No description provided for @profileDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm account deletion'**
  String get profileDeleteConfirmTitle;

  /// No description provided for @profileAccountData.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get profileAccountData;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profileNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get profileNotAdded;

  /// No description provided for @profileSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get profileSecurity;

  /// No description provided for @profileSignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Sign in first'**
  String get profileSignInFirst;

  /// No description provided for @profileLockEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled - tap to manage'**
  String get profileLockEnabled;

  /// No description provided for @profileLockDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled - tap to enable'**
  String get profileLockDisabled;

  /// No description provided for @profileAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get profileAppLock;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get profileChangePhoto;

  /// No description provided for @profileDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profileDisplayName;

  /// No description provided for @profileUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profileUsername;

  /// No description provided for @profileUseMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get profileUseMyLocation;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSaveChanges;

  /// No description provided for @profileAddressFilled.
  ///
  /// In en, this message translates to:
  /// **'Address filled from your current location.'**
  String get profileAddressFilled;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved successfully.'**
  String get profileSaved;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated.'**
  String get profilePhotoUpdated;

  /// No description provided for @authEmailRequiredShort.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get authEmailRequiredShort;

  /// No description provided for @authEmailInvalidShort.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get authEmailInvalidShort;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your details. Please try again.'**
  String get profileUpdateFailed;

  /// No description provided for @searchClearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear search history'**
  String get searchClearHistoryTitle;

  /// No description provided for @searchClearHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Delete all recent searches?'**
  String get searchClearHistoryBody;

  /// No description provided for @searchClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get searchClearAll;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for products...'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClear;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchNoRecent.
  ///
  /// In en, this message translates to:
  /// **'No recent searches yet.'**
  String get searchNoRecent;

  /// No description provided for @searchTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get searchTrending;

  /// No description provided for @searchMin2Chars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters to see suggestions.'**
  String get searchMin2Chars;

  /// No description provided for @searchSuggestionsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load suggestions right now.'**
  String get searchSuggestionsError;

  /// No description provided for @searchNoResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String searchNoResultsFor(Object query);

  /// No description provided for @searchTryDifferent.
  ///
  /// In en, this message translates to:
  /// **'Try different search words'**
  String get searchTryDifferent;

  /// No description provided for @searchSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Search suggestions'**
  String get searchSuggestions;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get searchProducts;

  /// No description provided for @searchLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get searchLoadMore;

  /// No description provided for @searchShowAllResults.
  ///
  /// In en, this message translates to:
  /// **'Show all results'**
  String get searchShowAllResults;

  /// No description provided for @searchCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get searchCategories;

  /// No description provided for @searchNoResultsTryAgain.
  ///
  /// In en, this message translates to:
  /// **'No results found. Try a different word.'**
  String get searchNoResultsTryAgain;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortPriceLowHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get sortPriceLowHigh;

  /// No description provided for @sortPriceHighLow.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get sortPriceHighLow;

  /// No description provided for @sortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sortTopRated;

  /// No description provided for @sortOnSale.
  ///
  /// In en, this message translates to:
  /// **'On sale'**
  String get sortOnSale;

  /// No description provided for @sortMostRelevant.
  ///
  /// In en, this message translates to:
  /// **'Most relevant'**
  String get sortMostRelevant;

  /// No description provided for @searchFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter: {label}'**
  String searchFilterLabel(Object label);

  /// No description provided for @cardUnavailableToBuy.
  ///
  /// In en, this message translates to:
  /// **'This product is currently unavailable for purchase'**
  String get cardUnavailableToBuy;

  /// No description provided for @cardAddToCartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add the product to the cart right now. Please try again.'**
  String get cardAddToCartFailed;

  /// No description provided for @cardPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get cardPrice;

  /// No description provided for @cardComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get cardComments;

  /// No description provided for @cardTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get cardTrending;

  /// No description provided for @variationPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose color / variation'**
  String get variationPickTitle;

  /// No description provided for @variationNone.
  ///
  /// In en, this message translates to:
  /// **'Sorry, no variations are currently available for these products.'**
  String get variationNone;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @variationFetchError.
  ///
  /// In en, this message translates to:
  /// **'Error fetching data: {error}'**
  String variationFetchError(Object error);

  /// No description provided for @addToCartSelectOptions.
  ///
  /// In en, this message translates to:
  /// **'Select options'**
  String get addToCartSelectOptions;

  /// No description provided for @addToCartInCart.
  ///
  /// In en, this message translates to:
  /// **'In cart'**
  String get addToCartInCart;

  /// No description provided for @errorTechnicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details (for developers)'**
  String get errorTechnicalDetails;

  /// No description provided for @orderShareStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String orderShareStatus(Object status);

  /// No description provided for @orderShareDate.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String orderShareDate(Object date);

  /// No description provided for @orderShareItemCount.
  ///
  /// In en, this message translates to:
  /// **'Number of products: {count}'**
  String orderShareItemCount(Object count);

  /// No description provided for @orderShareSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal: {amount}'**
  String orderShareSubtotal(Object amount);

  /// No description provided for @orderShareShipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping cost: {amount}'**
  String orderShareShipping(Object amount);

  /// No description provided for @orderShareTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand total: {amount}'**
  String orderShareTotal(Object amount);

  /// No description provided for @orderShareProducts.
  ///
  /// In en, this message translates to:
  /// **'Products:'**
  String get orderShareProducts;

  /// No description provided for @orderShareNoProducts.
  ///
  /// In en, this message translates to:
  /// **'- No products in this order'**
  String get orderShareNoProducts;

  /// No description provided for @commonProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get commonProduct;

  /// No description provided for @orderShareMoreItems.
  ///
  /// In en, this message translates to:
  /// **'- ... and {count} more products'**
  String orderShareMoreItems(Object count);

  /// No description provided for @orderShareTrackSubject.
  ///
  /// In en, this message translates to:
  /// **'Track order #{id}'**
  String orderShareTrackSubject(Object id);

  /// No description provided for @orderShareTrackText.
  ///
  /// In en, this message translates to:
  /// **'Track your order: {url}'**
  String orderShareTrackText(Object url);

  /// No description provided for @invoiceShareText.
  ///
  /// In en, this message translates to:
  /// **'Invoice: {url}'**
  String invoiceShareText(Object url);

  /// No description provided for @invoiceShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Order invoice #{id}'**
  String invoiceShareSubject(Object id);

  /// No description provided for @ticketShareText.
  ///
  /// In en, this message translates to:
  /// **'Support ticket: {url}'**
  String ticketShareText(Object url);

  /// No description provided for @ticketShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Support ticket #{id}'**
  String ticketShareSubject(Object id);

  /// No description provided for @commonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get orderStatusPending;

  /// No description provided for @orderStatusOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get orderStatusOutForDelivery;

  /// No description provided for @youMayAlsoLike.
  ///
  /// In en, this message translates to:
  /// **'You may also like'**
  String get youMayAlsoLike;

  /// No description provided for @pickedForYou.
  ///
  /// In en, this message translates to:
  /// **'Picked for you'**
  String get pickedForYou;

  /// No description provided for @categoryProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String categoryProductCount(Object count);

  /// No description provided for @categoryCollapse.
  ///
  /// In en, this message translates to:
  /// **'Hide subcategories'**
  String get categoryCollapse;

  /// No description provided for @categoryExpand.
  ///
  /// In en, this message translates to:
  /// **'Show subcategories'**
  String get categoryExpand;

  /// No description provided for @trackEnterOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter the order number'**
  String get trackEnterOrderLabel;

  /// No description provided for @trackOrderNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the order number'**
  String get trackOrderNumberRequired;

  /// No description provided for @trackOrderNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid order number'**
  String get trackOrderNumberInvalid;

  /// No description provided for @trackAction.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get trackAction;

  /// No description provided for @trackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not track the order. Check the number and try again.'**
  String get trackFailed;

  /// No description provided for @pendingOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending orders'**
  String get pendingOrdersTitle;

  /// No description provided for @pendingOrderSent.
  ///
  /// In en, this message translates to:
  /// **'Your order was sent successfully'**
  String get pendingOrderSent;

  /// No description provided for @pendingOrderInfo.
  ///
  /// In en, this message translates to:
  /// **'Your order will appear in the pending orders page until the payment is verified by the administration.'**
  String get pendingOrderInfo;

  /// No description provided for @pendingOrderNotify.
  ///
  /// In en, this message translates to:
  /// **'You will be notified as soon as a decision is made (accepted or rejected).'**
  String get pendingOrderNotify;

  /// No description provided for @pendingOrderViewStatus.
  ///
  /// In en, this message translates to:
  /// **'View order status'**
  String get pendingOrderViewStatus;

  /// No description provided for @commonBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get commonBackToHome;

  /// No description provided for @productsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load products right now.'**
  String get productsLoadError;

  /// No description provided for @productsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products right now'**
  String get productsEmpty;

  /// No description provided for @productsEmptySectionSoon.
  ///
  /// In en, this message translates to:
  /// **'Products will be added to this section soon.'**
  String get productsEmptySectionSoon;

  /// No description provided for @alertSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get alertSuccess;

  /// No description provided for @alertError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get alertError;

  /// No description provided for @alertWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get alertWarning;

  /// No description provided for @alertInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get alertInfo;

  /// No description provided for @alertOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get alertOk;

  /// No description provided for @alertLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get alertLoading;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get errorUnexpected;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errorNoInternet;

  /// No description provided for @errorSlowConnection.
  ///
  /// In en, this message translates to:
  /// **'The connection is slow. Please try again.'**
  String get errorSlowConnection;

  /// No description provided for @errorLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get errorLoginRequired;

  /// No description provided for @errorContentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The requested content is unavailable.'**
  String get errorContentUnavailable;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'A server error occurred. Please try later.'**
  String get errorServer;

  /// No description provided for @errorItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found.'**
  String get errorItemNotFound;

  /// No description provided for @errorInvalidData.
  ///
  /// In en, this message translates to:
  /// **'The entered data is invalid.'**
  String get errorInvalidData;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is currently unavailable. Please try later.'**
  String get errorServiceUnavailable;

  /// No description provided for @lockForcedLogout.
  ///
  /// In en, this message translates to:
  /// **'You were signed out due to repeated failed attempts.'**
  String get lockForcedLogout;

  /// No description provided for @lockBiometricBlocked.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are temporarily blocked. Use your PIN.'**
  String get lockBiometricBlocked;

  /// No description provided for @lockBiometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint not recognized. Try again or use your PIN.'**
  String get lockBiometricFailed;

  /// No description provided for @lockEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get lockEnterPin;

  /// No description provided for @lockUnlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To unlock the app and continue'**
  String get lockUnlockSubtitle;

  /// No description provided for @lockCooldown.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts — wait {seconds} seconds'**
  String lockCooldown(Object seconds);

  /// No description provided for @lockWrongPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get lockWrongPin;

  /// No description provided for @lockUseBiometric.
  ///
  /// In en, this message translates to:
  /// **'Sign in with fingerprint'**
  String get lockUseBiometric;

  /// No description provided for @lockForgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get lockForgotPin;

  /// No description provided for @reauthEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get reauthEnterPassword;

  /// No description provided for @reauthNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account is currently signed in.'**
  String get reauthNoAccount;

  /// No description provided for @reauthWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get reauthWrongPassword;

  /// No description provided for @reauthTitle.
  ///
  /// In en, this message translates to:
  /// **'Re-verify'**
  String get reauthTitle;

  /// No description provided for @reauthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account password to recreate your PIN.'**
  String get reauthSubtitle;

  /// No description provided for @shamStoreName.
  ///
  /// In en, this message translates to:
  /// **'Lexi Mega Store'**
  String get shamStoreName;

  /// No description provided for @shamInstructions.
  ///
  /// In en, this message translates to:
  /// **'Write the order number in the transfer notes, then upload the receipt photo.'**
  String get shamInstructions;

  /// No description provided for @shamNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get shamNoticeTitle;

  /// No description provided for @shamNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'If you do not upload the payment proof now, your order is saved in the side menu under the \"Incomplete ShamCash\" page.'**
  String get shamNoticeBody;

  /// No description provided for @shamConfigLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load ShamCash settings right now.'**
  String get shamConfigLoadFailed;

  /// No description provided for @shamPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required before uploading the payment proof.'**
  String get shamPhoneRequired;

  /// No description provided for @shamUploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment proof uploaded successfully.'**
  String get shamUploadSuccess;

  /// No description provided for @shamUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the payment proof right now. Please try again.'**
  String get shamUploadFailed;

  /// No description provided for @shamUploadInProgress.
  ///
  /// In en, this message translates to:
  /// **'The payment proof for this order is already being uploaded.'**
  String get shamUploadInProgress;

  /// No description provided for @shamPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay with ShamCash'**
  String get shamPaymentTitle;

  /// No description provided for @shamConfigLoadFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not load ShamCash settings.'**
  String get shamConfigLoadFailedShort;

  /// No description provided for @shamQrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'QR is currently unavailable'**
  String get shamQrUnavailable;

  /// No description provided for @shamOrderNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Order number copied'**
  String get shamOrderNumberCopied;

  /// No description provided for @shamBarcodeText.
  ///
  /// In en, this message translates to:
  /// **'Barcode text (copy it and paste it in ShamCash)'**
  String get shamBarcodeText;

  /// No description provided for @shamCopyBarcode.
  ///
  /// In en, this message translates to:
  /// **'Copy barcode'**
  String get shamCopyBarcode;

  /// No description provided for @shamBarcodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Barcode text copied'**
  String get shamBarcodeCopied;

  /// No description provided for @shamPaymentProof.
  ///
  /// In en, this message translates to:
  /// **'Payment proof'**
  String get shamPaymentProof;

  /// No description provided for @shamUploadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Upload receipt photo'**
  String get shamUploadReceipt;

  /// No description provided for @shamChangeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get shamChangeImage;

  /// No description provided for @shamSendReceipt.
  ///
  /// In en, this message translates to:
  /// **'Send receipt'**
  String get shamSendReceipt;

  /// No description provided for @supportTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Support tickets'**
  String get supportTicketsTitle;

  /// No description provided for @supportNoTicketsNow.
  ///
  /// In en, this message translates to:
  /// **'No tickets right now'**
  String get supportNoTicketsNow;

  /// No description provided for @supportCreateNewTicket.
  ///
  /// In en, this message translates to:
  /// **'Create a new ticket'**
  String get supportCreateNewTicket;

  /// No description provided for @commonCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get commonCustomer;

  /// No description provided for @supportMyTickets.
  ///
  /// In en, this message translates to:
  /// **'My tickets'**
  String get supportMyTickets;

  /// No description provided for @supportCreateTicket.
  ///
  /// In en, this message translates to:
  /// **'Create ticket'**
  String get supportCreateTicket;

  /// No description provided for @supportTicketNumber.
  ///
  /// In en, this message translates to:
  /// **'Ticket #{id}'**
  String supportTicketNumber(Object id);

  /// No description provided for @supportNoTicketsYet.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get supportNoTicketsYet;

  /// No description provided for @supportCreateHint.
  ///
  /// In en, this message translates to:
  /// **'Create a new ticket and we will reply as soon as possible.'**
  String get supportCreateHint;

  /// No description provided for @legalConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Agree to the terms and privacy policy'**
  String get legalConsentTitle;

  /// No description provided for @legalConsentIntro.
  ///
  /// In en, this message translates to:
  /// **'Before using the app, we need your consent on how we handle the data required to run the store and serve orders.'**
  String get legalConsentIntro;

  /// No description provided for @legalDataCollectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Data we may collect'**
  String get legalDataCollectedTitle;

  /// No description provided for @legalDataCollectedBody.
  ///
  /// In en, this message translates to:
  /// **'Name, phone number, address, city, order data, cart, favorites, payment data or proof of payment when needed, device notification token, and technical data and error logs to improve stability.'**
  String get legalDataCollectedBody;

  /// No description provided for @legalDataWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why we collect data'**
  String get legalDataWhyTitle;

  /// No description provided for @legalDataWhyBody.
  ///
  /// In en, this message translates to:
  /// **'Creating the account, completing orders, delivery, support, order-related notifications, improving performance, preventing errors, and securing the account.'**
  String get legalDataWhyBody;

  /// No description provided for @legalPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password and session'**
  String get legalPasswordTitle;

  /// No description provided for @legalPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'The password is never shown inside the app, and the session is handled using secure tokens.'**
  String get legalPasswordBody;

  /// No description provided for @legalLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get legalLocationTitle;

  /// No description provided for @legalLocationBody.
  ///
  /// In en, this message translates to:
  /// **'We only request the location when you choose to use my location to fill in the address.'**
  String get legalLocationBody;

  /// No description provided for @legalAgreeContinue.
  ///
  /// In en, this message translates to:
  /// **'I agree and continue'**
  String get legalAgreeContinue;

  /// No description provided for @legalPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get legalPrivacyPolicy;

  /// No description provided for @legalTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTermsOfUse;

  /// No description provided for @legalHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and privacy'**
  String get legalHubTitle;

  /// No description provided for @legalHubIntro.
  ///
  /// In en, this message translates to:
  /// **'You can review the app terms of use and privacy policy at any time.'**
  String get legalHubIntro;

  /// No description provided for @legalPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What data we collect, why, and how we protect it'**
  String get legalPrivacySubtitle;

  /// No description provided for @legalTermsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rules for using the app, orders, payment and delivery'**
  String get legalTermsSubtitle;

  /// No description provided for @badgeNewArrival.
  ///
  /// In en, this message translates to:
  /// **'New arrival'**
  String get badgeNewArrival;

  /// No description provided for @badgeBestSeller.
  ///
  /// In en, this message translates to:
  /// **'Best seller'**
  String get badgeBestSeller;

  /// No description provided for @badgeTrendingNow.
  ///
  /// In en, this message translates to:
  /// **'Trending now'**
  String get badgeTrendingNow;

  /// No description provided for @badgePopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get badgePopular;

  /// No description provided for @quickOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'Flash offers'**
  String get quickOffersTitle;

  /// No description provided for @quickOffersEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get quickOffersEnded;

  /// No description provided for @quickOffersEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in {duration}'**
  String quickOffersEndsIn(Object duration);

  /// No description provided for @shippingCitiesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load cities'**
  String get shippingCitiesLoadFailed;

  /// No description provided for @shippingNoCities.
  ///
  /// In en, this message translates to:
  /// **'No cities available'**
  String get shippingNoCities;

  /// No description provided for @shippingSelectCity.
  ///
  /// In en, this message translates to:
  /// **'Select city'**
  String get shippingSelectCity;

  /// No description provided for @deepLinkOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening the product page...'**
  String get deepLinkOpening;

  /// No description provided for @deepLinkOpenFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not open the product from the link.'**
  String get deepLinkOpenFailedShort;

  /// No description provided for @deepLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'The product link is invalid.'**
  String get deepLinkInvalid;

  /// No description provided for @deepLinkNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not find this product.'**
  String get deepLinkNotFound;

  /// No description provided for @deepLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the product from the link right now.'**
  String get deepLinkOpenFailed;

  /// No description provided for @ticketCatShipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get ticketCatShipping;

  /// No description provided for @ticketCatPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get ticketCatPayment;

  /// No description provided for @ticketCatTechnical.
  ///
  /// In en, this message translates to:
  /// **'Technical issue'**
  String get ticketCatTechnical;

  /// No description provided for @ticketCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get ticketCatOther;

  /// No description provided for @ticketPriLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get ticketPriLow;

  /// No description provided for @ticketPriMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get ticketPriMedium;

  /// No description provided for @ticketPriHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get ticketPriHigh;

  /// No description provided for @ticketPriUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get ticketPriUrgent;

  /// No description provided for @ticketCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the ticket right now.'**
  String get ticketCreateFailed;

  /// No description provided for @ticketCreated.
  ///
  /// In en, this message translates to:
  /// **'Ticket created successfully'**
  String get ticketCreated;

  /// No description provided for @ticketContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get ticketContactSupport;

  /// No description provided for @ticketNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid name'**
  String get ticketNameInvalid;

  /// No description provided for @ticketPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get ticketPhoneInvalid;

  /// No description provided for @ticketEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get ticketEmailOptional;

  /// No description provided for @ticketSubject.
  ///
  /// In en, this message translates to:
  /// **'Issue title'**
  String get ticketSubject;

  /// No description provided for @ticketSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Issue title is required'**
  String get ticketSubjectRequired;

  /// No description provided for @ticketDetails.
  ///
  /// In en, this message translates to:
  /// **'Issue details'**
  String get ticketDetails;

  /// No description provided for @ticketDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Write clear details about the issue...'**
  String get ticketDetailsHint;

  /// No description provided for @ticketDetailsMin.
  ///
  /// In en, this message translates to:
  /// **'Please write the issue details (at least 10 characters).'**
  String get ticketDetailsMin;

  /// No description provided for @ticketType.
  ///
  /// In en, this message translates to:
  /// **'Issue type'**
  String get ticketType;

  /// No description provided for @ticketPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get ticketPriority;

  /// No description provided for @ticketCatGeneral.
  ///
  /// In en, this message translates to:
  /// **'General inquiry'**
  String get ticketCatGeneral;

  /// No description provided for @ticketCatBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing and payments'**
  String get ticketCatBilling;

  /// No description provided for @ticketCatOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders and shipping'**
  String get ticketCatOrders;

  /// No description provided for @errorUnexpectedShort.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get errorUnexpectedShort;

  /// No description provided for @ticketSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Summarize the issue in a few words'**
  String get ticketSubjectHint;

  /// No description provided for @ticketSubjectRequiredPlease.
  ///
  /// In en, this message translates to:
  /// **'Please enter the issue title'**
  String get ticketSubjectRequiredPlease;

  /// No description provided for @ticketSubjectShort.
  ///
  /// In en, this message translates to:
  /// **'The title is too short'**
  String get ticketSubjectShort;

  /// No description provided for @ticketCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get ticketCategory;

  /// No description provided for @ticketDetailsHint2.
  ///
  /// In en, this message translates to:
  /// **'Explain the issue in detail...'**
  String get ticketDetailsHint2;

  /// No description provided for @ticketDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the issue details'**
  String get ticketDetailsRequired;

  /// No description provided for @ticketDetailsMoreDetail.
  ///
  /// In en, this message translates to:
  /// **'Please write a more detailed description (at least 10 characters)'**
  String get ticketDetailsMoreDetail;

  /// No description provided for @ticketCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create ticket'**
  String get ticketCreateAction;

  /// No description provided for @ticketAccessLogin.
  ///
  /// In en, this message translates to:
  /// **'Could not access the ticket. Please sign in and try again.'**
  String get ticketAccessLogin;

  /// No description provided for @ticketLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the ticket.'**
  String get ticketLoadFailed;

  /// No description provided for @ticketNewReply.
  ///
  /// In en, this message translates to:
  /// **'New reply from support'**
  String get ticketNewReply;

  /// No description provided for @ticketAccessFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not access the ticket.'**
  String get ticketAccessFailed;

  /// No description provided for @ticketSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the message.'**
  String get ticketSendFailed;

  /// No description provided for @ticketAttachmentUploaded.
  ///
  /// In en, this message translates to:
  /// **'Attachment uploaded successfully.'**
  String get ticketAttachmentUploaded;

  /// No description provided for @ticketAttachmentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the attachment.'**
  String get ticketAttachmentFailed;

  /// No description provided for @ticketClosedRated.
  ///
  /// In en, this message translates to:
  /// **'Ticket closed and rating saved.'**
  String get ticketClosedRated;

  /// No description provided for @ticketRatingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the rating right now.'**
  String get ticketRatingFailed;

  /// No description provided for @ticketSupportTicket.
  ///
  /// In en, this message translates to:
  /// **'Support ticket'**
  String get ticketSupportTicket;

  /// No description provided for @ticketDataLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the ticket data.'**
  String get ticketDataLoadFailed;

  /// No description provided for @ticketCloseAndRate.
  ///
  /// In en, this message translates to:
  /// **'Close ticket and rate support'**
  String get ticketCloseAndRate;

  /// No description provided for @ticketMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Type your message...'**
  String get ticketMessageHint;

  /// No description provided for @ticketStatusLine.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String ticketStatusLine(Object status);

  /// No description provided for @ticketPdfFile.
  ///
  /// In en, this message translates to:
  /// **'PDF file'**
  String get ticketPdfFile;

  /// No description provided for @ticketImageAttached.
  ///
  /// In en, this message translates to:
  /// **'Attached image'**
  String get ticketImageAttached;

  /// No description provided for @ticketRateSupport.
  ///
  /// In en, this message translates to:
  /// **'Rate your support experience'**
  String get ticketRateSupport;

  /// No description provided for @ticketCloseWithRating.
  ///
  /// In en, this message translates to:
  /// **'Close ticket with rating'**
  String get ticketCloseWithRating;

  /// No description provided for @ticketNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Add your note (optional)'**
  String get ticketNoteOptional;

  /// No description provided for @ticketSaveRating.
  ///
  /// In en, this message translates to:
  /// **'Save rating'**
  String get ticketSaveRating;

  /// No description provided for @ticketClose.
  ///
  /// In en, this message translates to:
  /// **'Close ticket'**
  String get ticketClose;

  /// No description provided for @ticketsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load tickets.'**
  String get ticketsLoadFailed;

  /// No description provided for @ticketFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch the ticket data.'**
  String get ticketFetchFailed;

  /// No description provided for @ticketCloseFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not close the ticket right now.'**
  String get ticketCloseFailed;

  /// No description provided for @ticketRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh the conversation.'**
  String get ticketRefreshFailed;

  /// No description provided for @termsUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Using the app'**
  String get termsUseTitle;

  /// No description provided for @termsUseBody1.
  ///
  /// In en, this message translates to:
  /// **'The app is used to browse products, create an account, manage orders, contact support, and receive order-related updates.'**
  String get termsUseBody1;

  /// No description provided for @termsUseBody2.
  ///
  /// In en, this message translates to:
  /// **'The app must be used lawfully and without attempting to disrupt or abuse the service.'**
  String get termsUseBody2;

  /// No description provided for @termsAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get termsAccountsTitle;

  /// No description provided for @termsAccountsBody1.
  ///
  /// In en, this message translates to:
  /// **'Users are responsible for the accuracy of the data they provide, such as name, phone number and address, and for keeping their sign-in details confidential.'**
  String get termsAccountsBody1;

  /// No description provided for @termsOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders, prices and offers'**
  String get termsOrdersTitle;

  /// No description provided for @termsOrdersBody1.
  ///
  /// In en, this message translates to:
  /// **'Prices and offers are shown according to the data available from the store. Some offers may be limited by time or quantity, and appear only while active.'**
  String get termsOrdersBody1;

  /// No description provided for @termsOrdersBody2.
  ///
  /// In en, this message translates to:
  /// **'Product availability or price may change before the final order confirmation, depending on store stock and policies.'**
  String get termsOrdersBody2;

  /// No description provided for @termsPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment and delivery'**
  String get termsPaymentTitle;

  /// No description provided for @termsPaymentBody1.
  ///
  /// In en, this message translates to:
  /// **'Payment and delivery depend on the methods available in the app and in the service areas. The store may request proof of payment when a payment method requires it.'**
  String get termsPaymentBody1;

  /// No description provided for @termsPaymentBody2.
  ///
  /// In en, this message translates to:
  /// **'A valid address and phone number must be entered to facilitate contact and delivery.'**
  String get termsPaymentBody2;

  /// No description provided for @termsCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellation and returns'**
  String get termsCancelTitle;

  /// No description provided for @termsCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Cancellation or return requests are subject to the store policy, the order status and the nature of the product. You can contact support to inquire about ongoing orders.'**
  String get termsCancelBody;

  /// No description provided for @termsLiabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Limitation of liability'**
  String get termsLiabilityTitle;

  /// No description provided for @termsLiabilityBody.
  ///
  /// In en, this message translates to:
  /// **'We strive to keep data accurate and the service stable, but technical errors or availability changes may occur. The app is not responsible for any improper use or incorrect data entered by the user.'**
  String get termsLiabilityBody;

  /// No description provided for @termsContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get termsContactTitle;

  /// No description provided for @termsContactBody.
  ///
  /// In en, this message translates to:
  /// **'You can contact support from inside the app for any question about orders, your account, payment, delivery, or these terms.'**
  String get termsContactBody;

  /// No description provided for @termsFooter.
  ///
  /// In en, this message translates to:
  /// **'By using the app, you agree to these simplified terms for an online store.'**
  String get termsFooter;

  /// No description provided for @privacyCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'Data we collect'**
  String get privacyCollectTitle;

  /// No description provided for @privacyCollectBody1.
  ///
  /// In en, this message translates to:
  /// **'We may collect your name, phone number, address, city, order data, cart, favorites, payment data or proof of payment when needed, device notification token, and technical data and error logs that help us improve stability.'**
  String get privacyCollectBody1;

  /// No description provided for @privacyCollectBody2.
  ///
  /// In en, this message translates to:
  /// **'We only request the location when the user taps the option to use my location to fill in the address.'**
  String get privacyCollectBody2;

  /// No description provided for @privacyWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why we collect data'**
  String get privacyWhyTitle;

  /// No description provided for @privacyWhyBody.
  ///
  /// In en, this message translates to:
  /// **'We use data to create the account, complete orders, prepare delivery, provide support, send order-related notifications, improve performance, prevent errors, and protect the account.'**
  String get privacyWhyBody;

  /// No description provided for @privacyShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Data sharing'**
  String get privacyShareTitle;

  /// No description provided for @privacyShareBody.
  ///
  /// In en, this message translates to:
  /// **'We may share only the necessary data with service providers such as payment, delivery, notifications, analytics or error monitoring services, to the extent required to operate the order and the service.'**
  String get privacyShareBody;

  /// No description provided for @privacyStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage and protection'**
  String get privacyStorageTitle;

  /// No description provided for @privacyStorageBody.
  ///
  /// In en, this message translates to:
  /// **'We handle the session using secure tokens and never show the password inside the app. We use the storage mechanisms available on the system to protect session and sensitive data.'**
  String get privacyStorageBody;

  /// No description provided for @privacyRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Retention and deletion'**
  String get privacyRetentionTitle;

  /// No description provided for @privacyRetentionBody.
  ///
  /// In en, this message translates to:
  /// **'We keep data for as long as needed to operate the account, orders, support and legal obligations. When the account is deleted, the data linked to it is deleted or requested to be deleted according to legal requirements and ongoing orders.'**
  String get privacyRetentionBody;

  /// No description provided for @privacyRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'User rights'**
  String get privacyRightsTitle;

  /// No description provided for @privacyRightsBody.
  ///
  /// In en, this message translates to:
  /// **'Users can request to update their data, inquire about how it is used, or request account deletion from inside the app when supported by the server.'**
  String get privacyRightsBody;

  /// No description provided for @privacyContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contacting the store'**
  String get privacyContactTitle;

  /// No description provided for @privacyContactBody.
  ///
  /// In en, this message translates to:
  /// **'For any question about privacy or data, you can contact support from inside the app or through the store official channels.'**
  String get privacyContactBody;

  /// No description provided for @privacyFooter.
  ///
  /// In en, this message translates to:
  /// **'Here we briefly and clearly explain how Lexi Mega Store handles your data inside the app.'**
  String get privacyFooter;

  /// No description provided for @invoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceTitle;

  /// No description provided for @invoiceSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get invoiceSharePdf;

  /// No description provided for @invoiceDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get invoiceDownloadPdf;

  /// No description provided for @invoiceOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order invoice #{number}'**
  String invoiceOrderTitle(Object number);

  /// No description provided for @invoicePaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get invoicePaymentMethod;

  /// No description provided for @invoiceBuyerData.
  ///
  /// In en, this message translates to:
  /// **'Buyer details'**
  String get invoiceBuyerData;

  /// No description provided for @invoiceCourierData.
  ///
  /// In en, this message translates to:
  /// **'Courier details'**
  String get invoiceCourierData;

  /// No description provided for @invoiceCourierName.
  ///
  /// In en, this message translates to:
  /// **'Courier name'**
  String get invoiceCourierName;

  /// No description provided for @invoiceCourierPhone.
  ///
  /// In en, this message translates to:
  /// **'Courier phone'**
  String get invoiceCourierPhone;

  /// No description provided for @invoiceItems.
  ///
  /// In en, this message translates to:
  /// **'Invoice items'**
  String get invoiceItems;

  /// No description provided for @invoiceItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String invoiceItemsCount(Object count);

  /// No description provided for @invoiceNoItems.
  ///
  /// In en, this message translates to:
  /// **'No items available for this invoice.'**
  String get invoiceNoItems;

  /// No description provided for @invoiceQtyUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {qty}  •  Unit price: {price}'**
  String invoiceQtyUnitPrice(Object qty, Object price);

  /// No description provided for @invoiceDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get invoiceDiscount;

  /// No description provided for @invoiceTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get invoiceTax;

  /// No description provided for @invoiceFinalTotal.
  ///
  /// In en, this message translates to:
  /// **'Final total'**
  String get invoiceFinalTotal;

  /// No description provided for @invoiceVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify the invoice'**
  String get invoiceVerifyTitle;

  /// No description provided for @invoiceVerifyScan.
  ///
  /// In en, this message translates to:
  /// **'You can scan the QR code to verify the invoice electronically.'**
  String get invoiceVerifyScan;

  /// No description provided for @invoiceQrNote.
  ///
  /// In en, this message translates to:
  /// **'This QR code is for verifying the invoice.\nYou can open the verification page directly from the button below.'**
  String get invoiceQrNote;

  /// No description provided for @invoiceOpenVerify.
  ///
  /// In en, this message translates to:
  /// **'Open verification page'**
  String get invoiceOpenVerify;

  /// No description provided for @invoiceVerifyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The verification link is not available for this invoice right now.'**
  String get invoiceVerifyUnavailable;

  /// No description provided for @invoiceSignatureNote.
  ///
  /// In en, this message translates to:
  /// **'This invoice is from Lexi Mega Store and does not need a signature because it is electronically signed.'**
  String get invoiceSignatureNote;

  /// No description provided for @invoiceCannotDisplay.
  ///
  /// In en, this message translates to:
  /// **'Could not display the invoice inside the app.'**
  String get invoiceCannotDisplay;

  /// No description provided for @invoiceOpenInBrowserHint.
  ///
  /// In en, this message translates to:
  /// **'You can open the invoice in the browser.'**
  String get invoiceOpenInBrowserHint;

  /// No description provided for @invoiceOpenInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get invoiceOpenInBrowser;

  /// No description provided for @invoiceDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download the invoice: {error}'**
  String invoiceDownloadFailed(Object error);

  /// No description provided for @invoiceShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the invoice: {error}'**
  String invoiceShareFailed(Object error);

  /// No description provided for @invoiceInvalidLink.
  ///
  /// In en, this message translates to:
  /// **'Invalid link.'**
  String get invoiceInvalidLink;

  /// No description provided for @invoiceOpenLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get invoiceOpenLinkFailed;

  /// No description provided for @lockPinSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the PIN. Please try again.'**
  String get lockPinSaveFailed;

  /// No description provided for @lockBiometricEnableFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not enable fingerprint.'**
  String get lockBiometricEnableFailed;

  /// No description provided for @lockConfirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get lockConfirmPin;

  /// No description provided for @lockCreatePin.
  ///
  /// In en, this message translates to:
  /// **'Create PIN'**
  String get lockCreatePin;

  /// No description provided for @lockReenterPin.
  ///
  /// In en, this message translates to:
  /// **'Re-enter the same code to confirm.'**
  String get lockReenterPin;

  /// No description provided for @lockEnter4Digits.
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit code to protect the app.'**
  String get lockEnter4Digits;

  /// No description provided for @lockPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The codes do not match. Try again.'**
  String get lockPinMismatch;

  /// No description provided for @lockRestartEntry.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get lockRestartEntry;

  /// No description provided for @lockSkipNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get lockSkipNow;

  /// No description provided for @lockEnableBiometric.
  ///
  /// In en, this message translates to:
  /// **'Enable fingerprint'**
  String get lockEnableBiometric;

  /// No description provided for @lockBiometricQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you want to unlock the app with your fingerprint instead of entering your PIN every time?'**
  String get lockBiometricQuestion;

  /// No description provided for @commonLaterAlt.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get commonLaterAlt;

  /// No description provided for @orderStatusDeliveredUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Delivered - unpaid'**
  String get orderStatusDeliveredUnpaid;

  /// No description provided for @checkoutUnknownAction.
  ///
  /// In en, this message translates to:
  /// **'We received order {orderId}, but this app version cannot complete the next payment step. Check My Orders or update the app.'**
  String checkoutUnknownAction(String orderId);

  /// No description provided for @checkoutPreviousUnresolved.
  ///
  /// In en, this message translates to:
  /// **'Your previous attempt got no reply. Check My Orders first, then press again if you want to send a new order.'**
  String get checkoutPreviousUnresolved;

  /// No description provided for @categoryProducts.
  ///
  /// In en, this message translates to:
  /// **'Category products'**
  String get categoryProducts;

  /// No description provided for @brandProducts.
  ///
  /// In en, this message translates to:
  /// **'Brand products'**
  String get brandProducts;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'{brandName} products'**
  String products(Object brandName);

  /// No description provided for @shamCash.
  ///
  /// In en, this message translates to:
  /// **'Sham Cash'**
  String get shamCash;

  /// No description provided for @typeTheOrderNumberHere.
  ///
  /// In en, this message translates to:
  /// **'Type the order number here...'**
  String get typeTheOrderNumberHere;

  /// No description provided for @anUnexpectedErrorOccurredPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get anUnexpectedErrorOccurredPleaseTry;

  /// No description provided for @unauthorizedAccess.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized access'**
  String get unauthorizedAccess;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @theConnectionTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The connection timed out'**
  String get theConnectionTimedOut;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknownError;

  /// No description provided for @invalidSecurityCertificate.
  ///
  /// In en, this message translates to:
  /// **'Invalid security certificate'**
  String get invalidSecurityCertificate;

  /// No description provided for @theRequestWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled'**
  String get theRequestWasCancelled;

  /// No description provided for @aServerErrorOccurredPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'A server error occurred. Please try again later.'**
  String get aServerErrorOccurredPleaseTry;

  /// No description provided for @theServerJwtSetupIsIncorrect.
  ///
  /// In en, this message translates to:
  /// **'The server JWT setup is incorrect. Check wp-config.php and that the Authorization header is passed through.'**
  String get theServerJwtSetupIsIncorrect;

  /// No description provided for @theConnectionWasRefusedByThe.
  ///
  /// In en, this message translates to:
  /// **'The connection was refused by the protection provider. Try another network or turn off Private DNS.'**
  String get theConnectionWasRefusedByThe;

  /// No description provided for @youDoNotHavePermissionTo.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this'**
  String get youDoNotHavePermissionTo;

  /// No description provided for @resourceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Resource not found'**
  String get resourceNotFound;

  /// No description provided for @tooManyRequestsPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Too many requests, please try again later'**
  String get tooManyRequestsPleaseTryAgain;

  /// No description provided for @confirmYourIdentityToOpenThe.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity to open the app'**
  String get confirmYourIdentityToOpenThe;

  /// No description provided for @accountDeletionIsCurrentlyUnavailableOn.
  ///
  /// In en, this message translates to:
  /// **'Account deletion is currently unavailable on the server. Please contact support.'**
  String get accountDeletionIsCurrentlyUnavailableOn;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @pleaseTurnOnLocationServicesOn.
  ///
  /// In en, this message translates to:
  /// **'Please turn on location services on your device.'**
  String get pleaseTurnOnLocationServicesOn;

  /// No description provided for @locationPermissionIsPermanentlyDeniedOpen.
  ///
  /// In en, this message translates to:
  /// **'Location permission is permanently denied. Open Settings.'**
  String get locationPermissionIsPermanentlyDeniedOpen;

  /// No description provided for @locationPermissionWasDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied.'**
  String get locationPermissionWasDenied;

  /// No description provided for @timedOutWhileGettingYourGps.
  ///
  /// In en, this message translates to:
  /// **'Timed out while getting your GPS location.'**
  String get timedOutWhileGettingYourGps;

  /// No description provided for @couldNotReadYourCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not read your current location right now.'**
  String get couldNotReadYourCurrentLocation;

  /// No description provided for @currentLocation2.
  ///
  /// In en, this message translates to:
  /// **'Current location ({lat}, {lng})'**
  String currentLocation2(Object lat, Object lng);

  /// No description provided for @youMustSignInToDelete.
  ///
  /// In en, this message translates to:
  /// **'You must sign in to delete your account.'**
  String get youMustSignInToDelete;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @signInFailedNoTokenWas.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed: no token was received.'**
  String get signInFailedNoTokenWas;

  /// No description provided for @couldNotUploadTheImageRight.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the image right now.'**
  String get couldNotUploadTheImageRight;

  /// No description provided for @couldNotCompleteTheRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the request.'**
  String get couldNotCompleteTheRequest;

  /// No description provided for @theBrowserCouldNotReachThe.
  ///
  /// In en, this message translates to:
  /// **'The browser could not reach the server. Check the CORS settings.'**
  String get theBrowserCouldNotReachThe;

  /// No description provided for @shopByBrand.
  ///
  /// In en, this message translates to:
  /// **'Shop by brand'**
  String get shopByBrand;

  /// No description provided for @couldNotReadTheCouponData.
  ///
  /// In en, this message translates to:
  /// **'Could not read the coupon data from the server.'**
  String get couldNotReadTheCouponData;

  /// No description provided for @couldNotApplyTheCouponRight.
  ///
  /// In en, this message translates to:
  /// **'Could not apply the coupon right now.'**
  String get couldNotApplyTheCouponRight;

  /// No description provided for @couponAppliedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Coupon applied successfully.'**
  String get couponAppliedSuccessfully;

  /// No description provided for @invalidCouponCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid coupon code.'**
  String get invalidCouponCode;

  /// No description provided for @shopByCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop by category'**
  String get shopByCategory;

  /// No description provided for @yourCartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty.'**
  String get yourCartIsEmpty;

  /// No description provided for @theOrderWasNotCreated.
  ///
  /// In en, this message translates to:
  /// **'The order was not created.'**
  String get theOrderWasNotCreated;

  /// No description provided for @couldNotCompleteTheOrderPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the order. Please try again.'**
  String get couldNotCompleteTheOrderPlease;

  /// No description provided for @aServerErrorOccurredPleaseTry2.
  ///
  /// In en, this message translates to:
  /// **'A server error occurred. Please try again.'**
  String get aServerErrorOccurredPleaseTry2;

  /// No description provided for @theInformationEnteredIsInvalidOr.
  ///
  /// In en, this message translates to:
  /// **'The information entered is invalid or incomplete.'**
  String get theInformationEnteredIsInvalidOr;

  /// No description provided for @pleaseSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get pleaseSignInAgain;

  /// No description provided for @cartUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Some items are no longer available'**
  String get cartUnavailableTitle;

  /// No description provided for @cartUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Remove them to continue. The rest of your cart stays as it is.'**
  String get cartUnavailableBody;

  /// No description provided for @cartUnavailableRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cartUnavailableRemove;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @allProducts.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get allProducts;

  /// No description provided for @sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale;

  /// No description provided for @bestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get bestSellers;

  /// No description provided for @onlineExclusive.
  ///
  /// In en, this message translates to:
  /// **'Online exclusive'**
  String get onlineExclusive;

  /// No description provided for @weeklyDeals.
  ///
  /// In en, this message translates to:
  /// **'Weekly deals'**
  String get weeklyDeals;

  /// No description provided for @clearance.
  ///
  /// In en, this message translates to:
  /// **'Clearance'**
  String get clearance;

  /// No description provided for @refurbished.
  ///
  /// In en, this message translates to:
  /// **'Refurbished'**
  String get refurbished;

  /// No description provided for @discoverOurTopPicks.
  ///
  /// In en, this message translates to:
  /// **'Discover our top picks'**
  String get discoverOurTopPicks;

  /// No description provided for @noProductsInThisTabRight.
  ///
  /// In en, this message translates to:
  /// **'No products in this tab right now'**
  String get noProductsInThisTabRight;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @theInvoiceLinkIsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'The invoice link is not available.'**
  String get theInvoiceLinkIsNotAvailable;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @invalidOrderId.
  ///
  /// In en, this message translates to:
  /// **'Invalid order ID.'**
  String get invalidOrderId;

  /// No description provided for @unsupportedInvoiceFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported invoice format'**
  String get unsupportedInvoiceFormat;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice {value}'**
  String invoice(Object value);

  /// No description provided for @invoice2.
  ///
  /// In en, this message translates to:
  /// **'Invoice #{value}'**
  String invoice2(Object value);

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status: {value}'**
  String status(Object value);

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date: {createdAt}'**
  String date(Object createdAt);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total: {value}'**
  String total(Object value);

  /// No description provided for @verifyInvoice.
  ///
  /// In en, this message translates to:
  /// **'Verify invoice'**
  String get verifyInvoice;

  /// No description provided for @scanTheQrCodeToVerify.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code to verify'**
  String get scanTheQrCodeToVerify;

  /// No description provided for @finalInvoice.
  ///
  /// In en, this message translates to:
  /// **'Final invoice'**
  String get finalInvoice;

  /// No description provided for @proformaInvoice.
  ///
  /// In en, this message translates to:
  /// **'Proforma invoice'**
  String get proformaInvoice;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get cashOnDelivery;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @carton.
  ///
  /// In en, this message translates to:
  /// **'Carton'**
  String get carton;

  /// No description provided for @pieces.
  ///
  /// In en, this message translates to:
  /// **' ({value} pieces)'**
  String pieces(Object value);

  /// No description provided for @piece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get piece;

  /// No description provided for @incompleteShamCashOrders.
  ///
  /// In en, this message translates to:
  /// **'Incomplete Sham Cash orders'**
  String get incompleteShamCashOrders;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order number: #{value}'**
  String orderNumber(Object value);

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount: {amountDisplay}'**
  String amount(Object amountDisplay);

  /// No description provided for @noIncompleteShamCashOrders.
  ///
  /// In en, this message translates to:
  /// **'No incomplete Sham Cash orders'**
  String get noIncompleteShamCashOrders;

  /// No description provided for @allYourShamCashOrdersHave.
  ///
  /// In en, this message translates to:
  /// **'All your Sham Cash orders have a receipt attached.'**
  String get allYourShamCashOrdersHave;

  /// No description provided for @pdfExportIsAvailableOnlyFor.
  ///
  /// In en, this message translates to:
  /// **'PDF export is available only for completed or processing orders.'**
  String get pdfExportIsAvailableOnlyFor;

  /// No description provided for @invoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Invoice details'**
  String get invoiceDetails;

  /// No description provided for @orderNumber2.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get orderNumber2;

  /// No description provided for @status2.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status2;

  /// No description provided for @thereAreNoProductsInThis.
  ///
  /// In en, this message translates to:
  /// **'There are no products in this invoice.'**
  String get thereAreNoProductsInThis;

  /// No description provided for @orderedProducts.
  ///
  /// In en, this message translates to:
  /// **'Ordered products'**
  String get orderedProducts;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @totals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get totals;

  /// No description provided for @finalTotal.
  ///
  /// In en, this message translates to:
  /// **'Final total:'**
  String get finalTotal;

  /// No description provided for @thisInvoiceIsIssuedByLexi.
  ///
  /// In en, this message translates to:
  /// **'This invoice is issued by Lexi Mega Store and needs no signature because it is electronically signed'**
  String get thisInvoiceIsIssuedByLexi;

  /// No description provided for @couldNotSubmitTheReviewRight.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the review right now. Please try again later.'**
  String get couldNotSubmitTheReviewRight;

  /// No description provided for @option.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get option;

  /// No description provided for @toConfirmTypeTheWordAnd.
  ///
  /// In en, this message translates to:
  /// **'To confirm, type the word \"Delete\" and then press Delete account. Nothing is reported as successful unless the server confirms it.'**
  String get toConfirmTypeTheWordAnd;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type Delete'**
  String get type;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome {value}'**
  String welcome(Object value);

  /// No description provided for @signInToSaveYourDetails.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your details and use them at checkout.'**
  String get signInToSaveYourDetails;

  /// No description provided for @youCanManageYourOrdersAnd.
  ///
  /// In en, this message translates to:
  /// **'You can manage your orders and details from this page.'**
  String get youCanManageYourOrdersAnd;

  /// No description provided for @youDoNotHavePermissionTo2.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to add a quick offer. Please sign in as a manager.'**
  String get youDoNotHavePermissionTo2;

  /// No description provided for @couldNotReachTheServerCheck.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your internet connection and try again.'**
  String get couldNotReachTheServerCheck;

  /// No description provided for @theServerConnectionTimedOutCheck.
  ///
  /// In en, this message translates to:
  /// **'The server connection timed out. Check your internet connection and try again.'**
  String get theServerConnectionTimedOutCheck;

  /// No description provided for @couldNotSaveTheQuickOffer.
  ///
  /// In en, this message translates to:
  /// **'Could not save the quick offer. Please try again.'**
  String get couldNotSaveTheQuickOffer;

  /// No description provided for @theSelectedProductDoesNotExist.
  ///
  /// In en, this message translates to:
  /// **'The selected product does not exist in the store.'**
  String get theSelectedProductDoesNotExist;

  /// No description provided for @invalidPriceTheOfferPriceMust.
  ///
  /// In en, this message translates to:
  /// **'Invalid price. The offer price must be lower than the original price and greater than zero.'**
  String get invalidPriceTheOfferPriceMust;

  /// No description provided for @invalidDatesTheStartDateMust.
  ///
  /// In en, this message translates to:
  /// **'Invalid dates. The start date must be before the end date.'**
  String get invalidDatesTheStartDateMust;

  /// No description provided for @couldNotCreateTheQuickOffer.
  ///
  /// In en, this message translates to:
  /// **'Could not create the quick offer because of a server error. Please try again.'**
  String get couldNotCreateTheQuickOffer;

  /// No description provided for @thereIsAConflictingOrDuplicate.
  ///
  /// In en, this message translates to:
  /// **'There is a conflicting or duplicate offer for this product.'**
  String get thereIsAConflictingOrDuplicate;

  /// No description provided for @quickOfferNotFound.
  ///
  /// In en, this message translates to:
  /// **'Quick offer not found.'**
  String get quickOfferNotFound;

  /// No description provided for @aCancelledOfferCannotBeActivated.
  ///
  /// In en, this message translates to:
  /// **'A cancelled offer cannot be activated.'**
  String get aCancelledOfferCannotBeActivated;

  /// No description provided for @anExpiredOfferCannotBeActivated.
  ///
  /// In en, this message translates to:
  /// **'An expired offer cannot be activated.'**
  String get anExpiredOfferCannotBeActivated;

  /// No description provided for @noChangesWereMadeToThe.
  ///
  /// In en, this message translates to:
  /// **'No changes were made to the offer.'**
  String get noChangesWereMadeToThe;

  /// No description provided for @couldNotUpdateTheQuickOffer.
  ///
  /// In en, this message translates to:
  /// **'Could not update the quick offer. Please try again.'**
  String get couldNotUpdateTheQuickOffer;

  /// No description provided for @couldNotDeleteTheQuickOffer.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the quick offer. Please try again.'**
  String get couldNotDeleteTheQuickOffer;

  /// No description provided for @unexpectedResponseFromTheServerPlease.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from the server. Please try again.'**
  String get unexpectedResponseFromTheServerPlease;

  /// No description provided for @theOfferDataIsIncorrectCheck.
  ///
  /// In en, this message translates to:
  /// **'The offer data is incorrect. Check the price, date and product.'**
  String get theOfferDataIsIncorrectCheck;

  /// No description provided for @theQuickOffersRouteIsNot.
  ///
  /// In en, this message translates to:
  /// **'The quick offers route is not available on the server.'**
  String get theQuickOffersRouteIsNot;

  /// No description provided for @aServerErrorOccurredWhileSaving.
  ///
  /// In en, this message translates to:
  /// **'A server error occurred while saving the offer. Please check the server logs.'**
  String get aServerErrorOccurredWhileSaving;

  /// No description provided for @theSelectedProductIsInvalidChoose.
  ///
  /// In en, this message translates to:
  /// **'The selected product is invalid. Choose a valid product.'**
  String get theSelectedProductIsInvalidChoose;

  /// No description provided for @theProductNameCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'The product name cannot be empty.'**
  String get theProductNameCannotBeEmpty;

  /// No description provided for @theOriginalPriceMustBeGreater.
  ///
  /// In en, this message translates to:
  /// **'The original price must be greater than zero.'**
  String get theOriginalPriceMustBeGreater;

  /// No description provided for @theOfferPriceMustBeGreater.
  ///
  /// In en, this message translates to:
  /// **'The offer price must be greater than zero.'**
  String get theOfferPriceMustBeGreater;

  /// No description provided for @theOfferPriceMustBeLower.
  ///
  /// In en, this message translates to:
  /// **'The offer price must be lower than the original price.'**
  String get theOfferPriceMustBeLower;

  /// No description provided for @theDiscountTypeMustBeFixed.
  ///
  /// In en, this message translates to:
  /// **'The discount type must be \"fixed\" or \"percentage\".'**
  String get theDiscountTypeMustBeFixed;

  /// No description provided for @theStartDateMustBeBefore.
  ///
  /// In en, this message translates to:
  /// **'The start date must be before the end date.'**
  String get theStartDateMustBeBefore;

  /// No description provided for @invalidStockRange.
  ///
  /// In en, this message translates to:
  /// **'Invalid stock range.'**
  String get invalidStockRange;

  /// No description provided for @h.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get h;

  /// No description provided for @m.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get m;

  /// No description provided for @freeShipping.
  ///
  /// In en, this message translates to:
  /// **'Free shipping'**
  String get freeShipping;

  /// No description provided for @addToGetFreeShipping.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} to get free shipping.'**
  String addToGetFreeShipping(Object amount);

  /// No description provided for @greatYourOrderNowQualifiesFor.
  ///
  /// In en, this message translates to:
  /// **'Great! Your order now qualifies for free shipping.'**
  String get greatYourOrderNowQualifiesFor;

  /// No description provided for @couldNotLoadTheSupportInbox.
  ///
  /// In en, this message translates to:
  /// **'Could not load the support inbox.'**
  String get couldNotLoadTheSupportInbox;

  /// No description provided for @couldNotLoadTheTicketDetails.
  ///
  /// In en, this message translates to:
  /// **'Could not load the ticket details.'**
  String get couldNotLoadTheTicketDetails;

  /// No description provided for @couldNotSendTheReply.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reply.'**
  String get couldNotSendTheReply;

  /// No description provided for @couldNotSaveTheNote.
  ///
  /// In en, this message translates to:
  /// **'Could not save the note.'**
  String get couldNotSaveTheNote;

  /// No description provided for @couldNotAssignTheStaffMember.
  ///
  /// In en, this message translates to:
  /// **'Could not assign the staff member.'**
  String get couldNotAssignTheStaffMember;

  /// No description provided for @couldNotUpdateTheTicket.
  ///
  /// In en, this message translates to:
  /// **'Could not update the ticket.'**
  String get couldNotUpdateTheTicket;

  /// No description provided for @couldNotLoadTheSavedReplies.
  ///
  /// In en, this message translates to:
  /// **'Could not load the saved replies.'**
  String get couldNotLoadTheSavedReplies;

  /// No description provided for @couldNotSaveTheSavedReplies.
  ///
  /// In en, this message translates to:
  /// **'Could not save the saved replies.'**
  String get couldNotSaveTheSavedReplies;

  /// No description provided for @couldNotLoadTheSupportStatistics.
  ///
  /// In en, this message translates to:
  /// **'Could not load the support statistics.'**
  String get couldNotLoadTheSupportStatistics;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @awaitingSupport.
  ///
  /// In en, this message translates to:
  /// **'Awaiting support'**
  String get awaitingSupport;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product #{productId}'**
  String product(Object productId);

  /// No description provided for @couldNotLoadTheImage.
  ///
  /// In en, this message translates to:
  /// **'Could not load the image'**
  String get couldNotLoadTheImage;

  /// No description provided for @commonDeleteWord.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDeleteWord;

  /// No description provided for @guestCustomerName.
  ///
  /// In en, this message translates to:
  /// **'valued customer'**
  String get guestCustomerName;

  /// No description provided for @invoiceProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get invoiceProduct;

  /// No description provided for @variationTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get variationTypeLabel;

  /// No description provided for @colorWord.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorWord;

  /// No description provided for @receiptVerified.
  ///
  /// In en, this message translates to:
  /// **'Receipt verified'**
  String get receiptVerified;

  /// No description provided for @serverJwtSetupErrorCheckJwt.
  ///
  /// In en, this message translates to:
  /// **'Server JWT setup error. Check JWT_AUTH_SECRET_KEY and that the Authorization header is passed through.'**
  String get serverJwtSetupErrorCheckJwt;

  /// No description provided for @thisAccountIsNotAllowedTo.
  ///
  /// In en, this message translates to:
  /// **'This account is not allowed to access the control panel.'**
  String get thisAccountIsNotAllowedTo;

  /// No description provided for @flashOffer.
  ///
  /// In en, this message translates to:
  /// **'Flash offer: {productName}'**
  String flashOffer(Object productName);

  /// No description provided for @workingOnIt.
  ///
  /// In en, this message translates to:
  /// **'Working on it'**
  String get workingOnIt;

  /// No description provided for @creatingAFlashOfferDraft.
  ///
  /// In en, this message translates to:
  /// **'Creating a flash offer draft...'**
  String get creatingAFlashOfferDraft;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @theOfferDraftWasCreatedAnd.
  ///
  /// In en, this message translates to:
  /// **'The offer draft was created and awaits approval.'**
  String get theOfferDraftWasCreatedAnd;

  /// No description provided for @couldNotComplete.
  ///
  /// In en, this message translates to:
  /// **'Could not complete'**
  String get couldNotComplete;

  /// No description provided for @couldNotCreateTheOfferDraft.
  ///
  /// In en, this message translates to:
  /// **'Could not create the offer draft right now.'**
  String get couldNotCreateTheOfferDraft;

  /// No description provided for @pinningTheProductToTheHome.
  ///
  /// In en, this message translates to:
  /// **'Pinning the product to the home page...'**
  String get pinningTheProductToTheHome;

  /// No description provided for @theProductWasPinnedToThe.
  ///
  /// In en, this message translates to:
  /// **'The product was pinned to the home page.'**
  String get theProductWasPinnedToThe;

  /// No description provided for @couldNotPinTheProductRight.
  ///
  /// In en, this message translates to:
  /// **'Could not pin the product right now.'**
  String get couldNotPinTheProductRight;

  /// No description provided for @chooseTheSectionToPinTo.
  ///
  /// In en, this message translates to:
  /// **'Choose the section to pin to'**
  String get chooseTheSectionToPinTo;

  /// No description provided for @flashOffers.
  ///
  /// In en, this message translates to:
  /// **'Flash offers'**
  String get flashOffers;

  /// No description provided for @trendingProducts.
  ///
  /// In en, this message translates to:
  /// **'Trending products'**
  String get trendingProducts;

  /// No description provided for @bestSellers2.
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get bestSellers2;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @opportunities.
  ///
  /// In en, this message translates to:
  /// **'Opportunities'**
  String get opportunities;

  /// No description provided for @wishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wishlist;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @suggestedBundles.
  ///
  /// In en, this message translates to:
  /// **'Suggested bundles'**
  String get suggestedBundles;

  /// No description provided for @stockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Stock alerts'**
  String get stockAlerts;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @couldNotLoadThePerformanceIndicators.
  ///
  /// In en, this message translates to:
  /// **'Could not load the performance indicators.'**
  String get couldNotLoadThePerformanceIndicators;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @productViews.
  ///
  /// In en, this message translates to:
  /// **'Product views'**
  String get productViews;

  /// No description provided for @addToCart2.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart2;

  /// No description provided for @checkoutStarted.
  ///
  /// In en, this message translates to:
  /// **'Checkout started'**
  String get checkoutStarted;

  /// No description provided for @purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @last24Hours.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get last24Hours;

  /// No description provided for @couldNotLoadTrendingProducts.
  ///
  /// In en, this message translates to:
  /// **'Could not load trending products.'**
  String get couldNotLoadTrendingProducts;

  /// No description provided for @noTrendingDataInTheSelected.
  ///
  /// In en, this message translates to:
  /// **'No trending data in the selected period.'**
  String get noTrendingDataInTheSelected;

  /// No description provided for @viewsCartPurchases.
  ///
  /// In en, this message translates to:
  /// **'Views: {value}  •  Cart: {value2}  •  Purchases: {value3}'**
  String viewsCartPurchases(Object value, Object value2, Object value3);

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score {value} • {value2}'**
  String score(Object value, Object value2);

  /// No description provided for @couldNotLoadTheOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Could not load the opportunities.'**
  String get couldNotLoadTheOpportunities;

  /// No description provided for @noCriticalOpportunitiesRightNow.
  ///
  /// In en, this message translates to:
  /// **'No critical opportunities right now.'**
  String get noCriticalOpportunitiesRightNow;

  /// No description provided for @viewsCartPurchases2.
  ///
  /// In en, this message translates to:
  /// **'Views {value} • Cart {value2} • Purchases {value3}'**
  String viewsCartPurchases2(Object value, Object value2, Object value3);

  /// No description provided for @conversion.
  ///
  /// In en, this message translates to:
  /// **'Conversion {conversionPercent}% • {value}'**
  String conversion(Object conversionPercent, Object value);

  /// No description provided for @createFlashOffer.
  ///
  /// In en, this message translates to:
  /// **'Create flash offer'**
  String get createFlashOffer;

  /// No description provided for @pinToHomePage.
  ///
  /// In en, this message translates to:
  /// **'Pin to home page'**
  String get pinToHomePage;

  /// No description provided for @couldNotLoadWishlistData.
  ///
  /// In en, this message translates to:
  /// **'Could not load wishlist data.'**
  String get couldNotLoadWishlistData;

  /// No description provided for @noWishlistDataYet.
  ///
  /// In en, this message translates to:
  /// **'No wishlist data yet.'**
  String get noWishlistDataYet;

  /// No description provided for @addedToWishlists.
  ///
  /// In en, this message translates to:
  /// **'Added to wishlists: {value}'**
  String addedToWishlists(Object value);

  /// No description provided for @couldNotLoadSearchAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Could not load search analytics.'**
  String get couldNotLoadSearchAnalytics;

  /// No description provided for @topSearches.
  ///
  /// In en, this message translates to:
  /// **'Top searches'**
  String get topSearches;

  /// No description provided for @noSearchDataYet.
  ///
  /// In en, this message translates to:
  /// **'No search data yet.'**
  String get noSearchDataYet;

  /// No description provided for @times.
  ///
  /// In en, this message translates to:
  /// **'{value} times'**
  String times(Object value);

  /// No description provided for @searchesWithNoResults.
  ///
  /// In en, this message translates to:
  /// **'Searches with no results'**
  String get searchesWithNoResults;

  /// No description provided for @noSearchesWithoutResults.
  ///
  /// In en, this message translates to:
  /// **'No searches without results.'**
  String get noSearchesWithoutResults;

  /// No description provided for @withoutResultsSearches.
  ///
  /// In en, this message translates to:
  /// **'{value} without results • {value2} searches'**
  String withoutResultsSearches(Object value, Object value2);

  /// No description provided for @chooseAProductToAnalyzeBundles.
  ///
  /// In en, this message translates to:
  /// **'Choose a product to analyze bundles'**
  String get chooseAProductToAnalyzeBundles;

  /// No description provided for @couldNotLoadTheSuggestedProducts.
  ///
  /// In en, this message translates to:
  /// **'Could not load the suggested products.'**
  String get couldNotLoadTheSuggestedProducts;

  /// No description provided for @noProductsAvailableForBundleAnalysis.
  ///
  /// In en, this message translates to:
  /// **'No products available for bundle analysis.'**
  String get noProductsAvailableForBundleAnalysis;

  /// No description provided for @couldNotLoadTheSuggestedBundles.
  ///
  /// In en, this message translates to:
  /// **'Could not load the suggested bundles.'**
  String get couldNotLoadTheSuggestedBundles;

  /// No description provided for @chooseAProductFirstToSee.
  ///
  /// In en, this message translates to:
  /// **'Choose a product first to see what is bought with it.'**
  String get chooseAProductFirstToSee;

  /// No description provided for @noSuggestedBundlesForThisProduct.
  ///
  /// In en, this message translates to:
  /// **'No suggested bundles for this product in the current period.'**
  String get noSuggestedBundlesForThisProduct;

  /// No description provided for @mainProduct.
  ///
  /// In en, this message translates to:
  /// **'Main product: {value}'**
  String mainProduct(Object value);

  /// No description provided for @boughtTogetherTimes.
  ///
  /// In en, this message translates to:
  /// **'Bought together {value} times'**
  String boughtTogetherTimes(Object value);

  /// No description provided for @couldNotLoadStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Could not load stock alerts.'**
  String get couldNotLoadStockAlerts;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @noProductsAreOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'No products are out of stock.'**
  String get noProductsAreOutOfStock;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock: {value}'**
  String stock(Object value);

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// No description provided for @noProductsAreLowOnStock.
  ///
  /// In en, this message translates to:
  /// **'No products are low on stock.'**
  String get noProductsAreLowOnStock;

  /// No description provided for @availableMinimum.
  ///
  /// In en, this message translates to:
  /// **'Available {value} • Minimum {value2}'**
  String availableMinimum(Object value, Object value2);

  /// No description provided for @highDemandLowStock.
  ///
  /// In en, this message translates to:
  /// **'High demand + low stock'**
  String get highDemandLowStock;

  /// No description provided for @noHighDemandLowStockCases.
  ///
  /// In en, this message translates to:
  /// **'No high-demand, low-stock cases right now.'**
  String get noHighDemandLowStockCases;

  /// No description provided for @msg7dayviewsavailable.
  ///
  /// In en, this message translates to:
  /// **'7-day views: {value} • Available: {value2}'**
  String msg7dayviewsavailable(Object value, Object value2);

  /// No description provided for @conversionTodayVsTheLast7.
  ///
  /// In en, this message translates to:
  /// **'Conversion: today vs the last 7 days'**
  String get conversionTodayVsTheLast7;

  /// No description provided for @today7Days.
  ///
  /// In en, this message translates to:
  /// **'Today {value}% • 7 days {value2}%'**
  String today7Days(Object value, Object value2);

  /// No description provided for @conversionRate.
  ///
  /// In en, this message translates to:
  /// **'Conversion rate'**
  String get conversionRate;

  /// No description provided for @addToCartRate.
  ///
  /// In en, this message translates to:
  /// **'Add-to-cart rate'**
  String get addToCartRate;

  /// No description provided for @checkoutStartRate.
  ///
  /// In en, this message translates to:
  /// **'Checkout start rate'**
  String get checkoutStartRate;

  /// No description provided for @averageOrderValue.
  ///
  /// In en, this message translates to:
  /// **'Average order value'**
  String get averageOrderValue;

  /// No description provided for @addBanner.
  ///
  /// In en, this message translates to:
  /// **'Add banner'**
  String get addBanner;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @addTheFirstBanner.
  ///
  /// In en, this message translates to:
  /// **'Add the first banner'**
  String get addTheFirstBanner;

  /// No description provided for @thereIsNoHeroBannerSection.
  ///
  /// In en, this message translates to:
  /// **'There is no hero_banner section, so moving products will not appear on the home page.'**
  String get thereIsNoHeroBannerSection;

  /// No description provided for @theHeroBannerSectionIsOff.
  ///
  /// In en, this message translates to:
  /// **'The hero_banner section is off. Turn it on in Sections to show the moving products.'**
  String get theHeroBannerSectionIsOff;

  /// No description provided for @theHeroBannerSectionIsOn.
  ///
  /// In en, this message translates to:
  /// **'The hero_banner section is on but has no products. Add them with the \"Moving products\" button.'**
  String get theHeroBannerSectionIsOn;

  /// No description provided for @movingProductsOnTheHomePage.
  ///
  /// In en, this message translates to:
  /// **'Moving products on the home page come only from hero_banner ({heroItemsCount} products).'**
  String movingProductsOnTheHomePage(Object heroItemsCount);

  /// No description provided for @noBannersAreActiveSoThe.
  ///
  /// In en, this message translates to:
  /// **'No banners are active, so the preview shows all of them (including inactive ones).'**
  String get noBannersAreActiveSoThe;

  /// No description provided for @livePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get livePreview;

  /// No description provided for @nothingToPreview.
  ///
  /// In en, this message translates to:
  /// **'Nothing to preview'**
  String get nothingToPreview;

  /// No description provided for @banner.
  ///
  /// In en, this message translates to:
  /// **'Banner {value}'**
  String banner(Object value);

  /// No description provided for @noLink.
  ///
  /// In en, this message translates to:
  /// **'No link'**
  String get noLink;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @deleteBanner.
  ///
  /// In en, this message translates to:
  /// **'Delete banner'**
  String get deleteBanner;

  /// No description provided for @deleteThisBanner.
  ///
  /// In en, this message translates to:
  /// **'Delete this banner?'**
  String get deleteThisBanner;

  /// No description provided for @bannerEditor.
  ///
  /// In en, this message translates to:
  /// **'Banner editor'**
  String get bannerEditor;

  /// No description provided for @imageUrl.
  ///
  /// In en, this message translates to:
  /// **'Image URL *'**
  String get imageUrl;

  /// No description provided for @linkOnTapOptional.
  ///
  /// In en, this message translates to:
  /// **'Link on tap (optional)'**
  String get linkOnTapOptional;

  /// No description provided for @titleOptional.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get titleOptional;

  /// No description provided for @shortDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Short description (optional)'**
  String get shortDescriptionOptional;

  /// No description provided for @badge.
  ///
  /// In en, this message translates to:
  /// **'Badge'**
  String get badge;

  /// No description provided for @ctaText.
  ///
  /// In en, this message translates to:
  /// **'CTA text'**
  String get ctaText;

  /// No description provided for @textColor.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get textColor;

  /// No description provided for @badgeColor.
  ///
  /// In en, this message translates to:
  /// **'Badge color'**
  String get badgeColor;

  /// No description provided for @theImageUrlIsRequired.
  ///
  /// In en, this message translates to:
  /// **'The image URL is required.'**
  String get theImageUrlIsRequired;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @savingBanners.
  ///
  /// In en, this message translates to:
  /// **'Saving banners...'**
  String get savingBanners;

  /// No description provided for @bannersSaved.
  ///
  /// In en, this message translates to:
  /// **'Banners saved.'**
  String get bannersSaved;

  /// No description provided for @couldNotSaveTheBannersRight.
  ///
  /// In en, this message translates to:
  /// **'Could not save the banners right now.'**
  String get couldNotSaveTheBannersRight;

  /// No description provided for @confirmSchedule.
  ///
  /// In en, this message translates to:
  /// **'Confirm schedule'**
  String get confirmSchedule;

  /// No description provided for @chooseProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose product'**
  String get chooseProduct;

  /// No description provided for @setPrice.
  ///
  /// In en, this message translates to:
  /// **'Set price'**
  String get setPrice;

  /// No description provided for @syp.
  ///
  /// In en, this message translates to:
  /// **'SYP {value}'**
  String syp(Object value);

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @chooseACategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseACategory;

  /// No description provided for @chooseAProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose a product:'**
  String get chooseAProduct;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error: {e}'**
  String error(Object e);

  /// No description provided for @pleaseChooseAProductFirst.
  ///
  /// In en, this message translates to:
  /// **'Please choose a product first'**
  String get pleaseChooseAProductFirst;

  /// No description provided for @currentPrice.
  ///
  /// In en, this message translates to:
  /// **'Current price: {value}'**
  String currentPrice(Object value);

  /// No description provided for @offerPriceSyp.
  ///
  /// In en, this message translates to:
  /// **'Offer price (SYP)'**
  String get offerPriceSyp;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get endTime;

  /// No description provided for @pleaseChooseAProduct.
  ///
  /// In en, this message translates to:
  /// **'Please choose a product'**
  String get pleaseChooseAProduct;

  /// No description provided for @sorryThisProductIsCurrentlyOut.
  ///
  /// In en, this message translates to:
  /// **'Sorry, this product is currently out of stock'**
  String get sorryThisProductIsCurrentlyOut;

  /// No description provided for @pleaseSetTheOfferPrice.
  ///
  /// In en, this message translates to:
  /// **'Please set the offer price'**
  String get pleaseSetTheOfferPrice;

  /// No description provided for @enterAValidPriceGreaterThan.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price greater than zero'**
  String get enterAValidPriceGreaterThan;

  /// No description provided for @theOfferPriceMustBeLower2.
  ///
  /// In en, this message translates to:
  /// **'The offer price must be lower than the original price ({value})'**
  String theOfferPriceMustBeLower2(Object value);

  /// No description provided for @theEndDateMustBeIn.
  ///
  /// In en, this message translates to:
  /// **'The end date must be in the future'**
  String get theEndDateMustBeIn;

  /// No description provided for @theStartDateMustBeBefore2.
  ///
  /// In en, this message translates to:
  /// **'The start date must be before the end date'**
  String get theStartDateMustBeBefore2;

  /// No description provided for @attention.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get attention;

  /// No description provided for @theOfferStartTimeIsNow.
  ///
  /// In en, this message translates to:
  /// **'The offer start time is now in the past. Start the offer now?'**
  String get theOfferStartTimeIsNow;

  /// No description provided for @changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get changeTime;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startNow;

  /// No description provided for @theEndDateMustBeAfter.
  ///
  /// In en, this message translates to:
  /// **'The end date must be after the new start date'**
  String get theEndDateMustBeAfter;

  /// No description provided for @creatingTheOfferOnTheServer.
  ///
  /// In en, this message translates to:
  /// **'Creating the offer on the server...'**
  String get creatingTheOfferOnTheServer;

  /// No description provided for @offerCreated.
  ///
  /// In en, this message translates to:
  /// **'Offer created.'**
  String get offerCreated;

  /// No description provided for @thereAreNoProductsInThis2.
  ///
  /// In en, this message translates to:
  /// **'There are no products in this category'**
  String get thereAreNoProductsInThis2;

  /// No description provided for @couldNotLoadProducts.
  ///
  /// In en, this message translates to:
  /// **'Could not load products: {e}'**
  String couldNotLoadProducts(Object e);

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {err}'**
  String somethingWentWrong(Object err);

  /// No description provided for @ended.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get ended;

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduled;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get liveNow;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @offerEnded.
  ///
  /// In en, this message translates to:
  /// **'Offer ended'**
  String get offerEnded;

  /// No description provided for @offerCancelled.
  ///
  /// In en, this message translates to:
  /// **'Offer cancelled'**
  String get offerCancelled;

  /// No description provided for @startsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in:'**
  String get startsIn;

  /// No description provided for @liveNowEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Live now! Ends in:'**
  String get liveNowEndsIn;

  /// No description provided for @cancelOffer.
  ///
  /// In en, this message translates to:
  /// **'Cancel offer?'**
  String get cancelOffer;

  /// No description provided for @cancelTheOfferOn.
  ///
  /// In en, this message translates to:
  /// **'Cancel the offer on \"{value}\"?'**
  String cancelTheOfferOn(Object value);

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get yesCancel;

  /// No description provided for @activateOffer.
  ///
  /// In en, this message translates to:
  /// **'Activate offer?'**
  String get activateOffer;

  /// No description provided for @activateTheOfferOnAgain.
  ///
  /// In en, this message translates to:
  /// **'Activate the offer on \"{value}\" again?'**
  String activateTheOfferOnAgain(Object value);

  /// No description provided for @yesActivate.
  ///
  /// In en, this message translates to:
  /// **'Yes, activate'**
  String get yesActivate;

  /// No description provided for @thereAreNoOffersYet.
  ///
  /// In en, this message translates to:
  /// **'There are no offers yet'**
  String get thereAreNoOffersYet;

  /// No description provided for @addNewOffer.
  ///
  /// In en, this message translates to:
  /// **'Add new offer'**
  String get addNewOffer;

  /// No description provided for @sectionItems.
  ///
  /// In en, this message translates to:
  /// **'Section items: {value}'**
  String sectionItems(Object value);

  /// No description provided for @couldNotLoadTheSectionItems.
  ///
  /// In en, this message translates to:
  /// **'Could not load the section items.'**
  String get couldNotLoadTheSectionItems;

  /// No description provided for @searchForAProductToAdd.
  ///
  /// In en, this message translates to:
  /// **'Search for a product to add...'**
  String get searchForAProductToAdd;

  /// No description provided for @search2.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search2;

  /// No description provided for @thereAreNoItemsInThis.
  ///
  /// In en, this message translates to:
  /// **'There are no items in this section.'**
  String get thereAreNoItemsInThis;

  /// No description provided for @couldNotSearchRightNow.
  ///
  /// In en, this message translates to:
  /// **'Could not search right now.'**
  String get couldNotSearchRightNow;

  /// No description provided for @savingSectionItems.
  ///
  /// In en, this message translates to:
  /// **'Saving section items...'**
  String get savingSectionItems;

  /// No description provided for @sectionItemsSaved.
  ///
  /// In en, this message translates to:
  /// **'Section items saved.'**
  String get sectionItemsSaved;

  /// No description provided for @couldNotSaveTheSectionItems.
  ///
  /// In en, this message translates to:
  /// **'Could not save the section items.\n{e}'**
  String couldNotSaveTheSectionItems(Object e);

  /// No description provided for @couldNotLoadTheSections.
  ///
  /// In en, this message translates to:
  /// **'Could not load the sections.'**
  String get couldNotLoadTheSections;

  /// No description provided for @thereAreNoSectionsYet.
  ///
  /// In en, this message translates to:
  /// **'There are no sections yet.'**
  String get thereAreNoSectionsYet;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'{value} • Items: {value2}'**
  String items(Object value, Object value2);

  /// No description provided for @manageItems.
  ///
  /// In en, this message translates to:
  /// **'Manage items'**
  String get manageItems;

  /// No description provided for @savingSectionOrder.
  ///
  /// In en, this message translates to:
  /// **'Saving section order...'**
  String get savingSectionOrder;

  /// No description provided for @sectionOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Section order saved.'**
  String get sectionOrderSaved;

  /// No description provided for @couldNotSaveTheSectionOrder.
  ///
  /// In en, this message translates to:
  /// **'Could not save the section order.'**
  String get couldNotSaveTheSectionOrder;

  /// No description provided for @deleteSection.
  ///
  /// In en, this message translates to:
  /// **'Delete section'**
  String get deleteSection;

  /// No description provided for @permanentlyDeleteThisSection.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete this section?'**
  String get permanentlyDeleteThisSection;

  /// No description provided for @deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting...'**
  String get deleting;

  /// No description provided for @sectionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Section deleted.'**
  String get sectionDeleted;

  /// No description provided for @couldNotDeleteTheSection.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the section.'**
  String get couldNotDeleteTheSection;

  /// No description provided for @mainBanner.
  ///
  /// In en, this message translates to:
  /// **'Main banner'**
  String get mainBanner;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @offers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers;

  /// No description provided for @quickDeals.
  ///
  /// In en, this message translates to:
  /// **'Quick deals'**
  String get quickDeals;

  /// No description provided for @productPicks.
  ///
  /// In en, this message translates to:
  /// **'Product picks'**
  String get productPicks;

  /// No description provided for @horizontalProductSlider.
  ///
  /// In en, this message translates to:
  /// **'Horizontal product slider'**
  String get horizontalProductSlider;

  /// No description provided for @navigationCircles.
  ///
  /// In en, this message translates to:
  /// **'Navigation circles'**
  String get navigationCircles;

  /// No description provided for @bannerSlider.
  ///
  /// In en, this message translates to:
  /// **'Banner slider'**
  String get bannerSlider;

  /// No description provided for @compactGrid.
  ///
  /// In en, this message translates to:
  /// **'Compact grid'**
  String get compactGrid;

  /// No description provided for @invalidBackgroundColorUseAHex.
  ///
  /// In en, this message translates to:
  /// **'Invalid background color. Use a hex value (e.g. #FFFFFF or FFFFFF)'**
  String get invalidBackgroundColorUseAHex;

  /// No description provided for @invalidAccentColorUseAHex.
  ///
  /// In en, this message translates to:
  /// **'Invalid accent color. Use a hex value (e.g. #FFFFFF or FFFFFF)'**
  String get invalidAccentColorUseAHex;

  /// No description provided for @couldNotLoadTheCategories.
  ///
  /// In en, this message translates to:
  /// **'Could not load the categories.'**
  String get couldNotLoadTheCategories;

  /// No description provided for @noCategoriesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No categories available.'**
  String get noCategoriesAvailable;

  /// No description provided for @products2.
  ///
  /// In en, this message translates to:
  /// **'Products: {value}'**
  String products2(Object value);

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveOrder.
  ///
  /// In en, this message translates to:
  /// **'Save order'**
  String get saveOrder;

  /// No description provided for @saveTheCurrentCategoryOrder.
  ///
  /// In en, this message translates to:
  /// **'Save the current category order?'**
  String get saveTheCurrentCategoryOrder;

  /// No description provided for @orderSaved.
  ///
  /// In en, this message translates to:
  /// **'Order saved.'**
  String get orderSaved;

  /// No description provided for @couldNotSaveTheOrder.
  ///
  /// In en, this message translates to:
  /// **'Could not save the order.'**
  String get couldNotSaveTheOrder;

  /// No description provided for @couldNotLoadTheCategories2.
  ///
  /// In en, this message translates to:
  /// **'Could not load the categories.'**
  String get couldNotLoadTheCategories2;

  /// No description provided for @couldNotLoadTheCategoryProducts.
  ///
  /// In en, this message translates to:
  /// **'Could not load the category products.'**
  String get couldNotLoadTheCategoryProducts;

  /// No description provided for @searchForAProductInThe.
  ///
  /// In en, this message translates to:
  /// **'Search for a product in the category...'**
  String get searchForAProductInThe;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @otherProducts.
  ///
  /// In en, this message translates to:
  /// **'Other products'**
  String get otherProducts;

  /// No description provided for @resetOrder.
  ///
  /// In en, this message translates to:
  /// **'Reset order'**
  String get resetOrder;

  /// No description provided for @noPinnedProducts.
  ///
  /// In en, this message translates to:
  /// **'No pinned products.'**
  String get noPinnedProducts;

  /// No description provided for @noUnpinnedProducts.
  ///
  /// In en, this message translates to:
  /// **'No unpinned products.'**
  String get noUnpinnedProducts;

  /// No description provided for @savingOrder.
  ///
  /// In en, this message translates to:
  /// **'Saving order...'**
  String get savingOrder;

  /// No description provided for @productOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Product order saved.'**
  String get productOrderSaved;

  /// No description provided for @allManualOrderingForThisCategory.
  ///
  /// In en, this message translates to:
  /// **'All manual ordering for this category will be removed. Continue?'**
  String get allManualOrderingForThisCategory;

  /// No description provided for @resetting.
  ///
  /// In en, this message translates to:
  /// **'Resetting...'**
  String get resetting;

  /// No description provided for @orderReset.
  ///
  /// In en, this message translates to:
  /// **'Order reset.'**
  String get orderReset;

  /// No description provided for @couldNotResetTheOrder.
  ///
  /// In en, this message translates to:
  /// **'Could not reset the order.'**
  String get couldNotResetTheOrder;

  /// No description provided for @syp2.
  ///
  /// In en, this message translates to:
  /// **'SYP {value} • {value2}'**
  String syp2(Object value, Object value2);

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @onProduct.
  ///
  /// In en, this message translates to:
  /// **'On product: {value}'**
  String onProduct(Object value);

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @unapprove.
  ///
  /// In en, this message translates to:
  /// **'Unapprove'**
  String get unapprove;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews'**
  String get noReviews;

  /// No description provided for @noReviewsAwaitingModeration.
  ///
  /// In en, this message translates to:
  /// **'No reviews awaiting moderation'**
  String get noReviewsAwaitingModeration;

  /// No description provided for @noApprovedReviews.
  ///
  /// In en, this message translates to:
  /// **'No approved reviews'**
  String get noApprovedReviews;

  /// No description provided for @theTrashIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty'**
  String get theTrashIsEmpty;

  /// No description provided for @couldNotLoadTheNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not load the notification settings.'**
  String get couldNotLoadTheNotificationSettings;

  /// No description provided for @couldNotLoadTheFirebaseSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not load the Firebase settings.'**
  String get couldNotLoadTheFirebaseSettings;

  /// No description provided for @couldNotSaveTheFirebaseSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not save the Firebase settings.'**
  String get couldNotSaveTheFirebaseSettings;

  /// No description provided for @couldNotSendTheNotification.
  ///
  /// In en, this message translates to:
  /// **'Could not send the notification.'**
  String get couldNotSendTheNotification;

  /// No description provided for @couldNotLoadTheCampaignLog.
  ///
  /// In en, this message translates to:
  /// **'Could not load the campaign log.'**
  String get couldNotLoadTheCampaignLog;

  /// No description provided for @theOrderCannotBeApprovedBefore.
  ///
  /// In en, this message translates to:
  /// **'The order cannot be approved before the payment receipt is uploaded.'**
  String get theOrderCannotBeApprovedBefore;

  /// No description provided for @youAreNotAllowedToPerform.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to perform this action.'**
  String get youAreNotAllowedToPerform;

  /// No description provided for @couldNotCompleteTheActionCheck.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Check the details and try again.'**
  String get couldNotCompleteTheActionCheck;

  /// No description provided for @theServiceIsCurrentlyUnavailableTry.
  ///
  /// In en, this message translates to:
  /// **'The service is currently unavailable. Try again later.'**
  String get theServiceIsCurrentlyUnavailableTry;

  /// No description provided for @noCouponsAdded.
  ///
  /// In en, this message translates to:
  /// **'No coupons added.'**
  String get noCouponsAdded;

  /// No description provided for @used.
  ///
  /// In en, this message translates to:
  /// **'Used: {value} / {value2}'**
  String used(Object value, Object value2);

  /// No description provided for @expires.
  ///
  /// In en, this message translates to:
  /// **'Expires: {value}'**
  String expires(Object value);

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'{value}% off'**
  String off(Object value);

  /// No description provided for @fixedDiscount.
  ///
  /// In en, this message translates to:
  /// **'Fixed discount {value}'**
  String fixedDiscount(Object value);

  /// No description provided for @productDiscount.
  ///
  /// In en, this message translates to:
  /// **'Product discount {value}'**
  String productDiscount(Object value);

  /// No description provided for @deleteCoupon.
  ///
  /// In en, this message translates to:
  /// **'Delete coupon'**
  String get deleteCoupon;

  /// No description provided for @deleteTheCoupon.
  ///
  /// In en, this message translates to:
  /// **'Delete the coupon \"{value}\"?'**
  String deleteTheCoupon(Object value);

  /// No description provided for @editCoupon.
  ///
  /// In en, this message translates to:
  /// **'Edit coupon'**
  String get editCoupon;

  /// No description provided for @addCoupon.
  ///
  /// In en, this message translates to:
  /// **'Add coupon'**
  String get addCoupon;

  /// No description provided for @couponCode.
  ///
  /// In en, this message translates to:
  /// **'Coupon code'**
  String get couponCode;

  /// No description provided for @msgRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get msgRequired;

  /// No description provided for @discountType.
  ///
  /// In en, this message translates to:
  /// **'Discount type'**
  String get discountType;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get percentage;

  /// No description provided for @fixedCartDiscount.
  ///
  /// In en, this message translates to:
  /// **'Fixed cart discount'**
  String get fixedCartDiscount;

  /// No description provided for @fixedProductDiscount.
  ///
  /// In en, this message translates to:
  /// **'Fixed product discount'**
  String get fixedProductDiscount;

  /// No description provided for @discountValue.
  ///
  /// In en, this message translates to:
  /// **'Discount value'**
  String get discountValue;

  /// No description provided for @minimumOrderAmount.
  ///
  /// In en, this message translates to:
  /// **'Minimum order amount'**
  String get minimumOrderAmount;

  /// No description provided for @usageLimit.
  ///
  /// In en, this message translates to:
  /// **'Usage limit'**
  String get usageLimit;

  /// No description provided for @leaveEmptyForUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for unlimited'**
  String get leaveEmptyForUnlimited;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get expiryDate;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @individualUseOnly.
  ///
  /// In en, this message translates to:
  /// **'Individual use only'**
  String get individualUseOnly;

  /// No description provided for @excludeDiscountedProducts.
  ///
  /// In en, this message translates to:
  /// **'Exclude discounted products'**
  String get excludeDiscountedProducts;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @theAdminSessionHasEndedPlease.
  ///
  /// In en, this message translates to:
  /// **'The admin session has ended. Please sign in again.'**
  String get theAdminSessionHasEndedPlease;

  /// No description provided for @couldNotReachTheServerCheck2.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check the network and try again.'**
  String get couldNotReachTheServerCheck2;

  /// No description provided for @couldNotLoadTheCourierReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load the courier reports.'**
  String get couldNotLoadTheCourierReports;

  /// No description provided for @chooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose day'**
  String get chooseDay;

  /// No description provided for @loadingTheCourierLocation.
  ///
  /// In en, this message translates to:
  /// **'Loading the courier location...'**
  String get loadingTheCourierLocation;

  /// No description provided for @courierLocation.
  ///
  /// In en, this message translates to:
  /// **'Courier location'**
  String get courierLocation;

  /// No description provided for @noLocationRecordedForThisCourier.
  ///
  /// In en, this message translates to:
  /// **'No location recorded for this courier yet.'**
  String get noLocationRecordedForThisCourier;

  /// No description provided for @courierLocation2.
  ///
  /// In en, this message translates to:
  /// **'Courier location: {value}'**
  String courierLocation2(Object value);

  /// No description provided for @locationIsOutOfDate.
  ///
  /// In en, this message translates to:
  /// **'Location is out of date'**
  String get locationIsOutOfDate;

  /// No description provided for @lastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update: {value}'**
  String lastUpdate(Object value);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{value} minutes ago'**
  String minutesAgo(Object value);

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates: {value}, {value2}'**
  String coordinates(Object value, Object value2);

  /// No description provided for @accuracyM.
  ///
  /// In en, this message translates to:
  /// **'Accuracy: ±{value} m'**
  String accuracyM(Object value);

  /// No description provided for @startNavigation.
  ///
  /// In en, this message translates to:
  /// **'Start navigation'**
  String get startNavigation;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get openMap;

  /// No description provided for @refreshNow.
  ///
  /// In en, this message translates to:
  /// **'Refresh now'**
  String get refreshNow;

  /// No description provided for @settleCourierAccount.
  ///
  /// In en, this message translates to:
  /// **'Settle courier account'**
  String get settleCourierAccount;

  /// No description provided for @settleAllUncollectedCodAmountsFor.
  ///
  /// In en, this message translates to:
  /// **'Settle all uncollected (COD) amounts for courier {value}?\nTotal unsettled: {value2}'**
  String settleAllUncollectedCodAmountsFor(Object value, Object value2);

  /// No description provided for @confirmSettlement.
  ///
  /// In en, this message translates to:
  /// **'Confirm settlement'**
  String get confirmSettlement;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled {total}.'**
  String settled(Object total);

  /// No description provided for @settlementFailed.
  ///
  /// In en, this message translates to:
  /// **'Settlement failed: {value}'**
  String settlementFailed(Object value);

  /// No description provided for @courierPerformanceDetails.
  ///
  /// In en, this message translates to:
  /// **'Courier performance details'**
  String get courierPerformanceDetails;

  /// No description provided for @noCourierDataForTheCurrent.
  ///
  /// In en, this message translates to:
  /// **'No courier data for the current filters.'**
  String get noCourierDataForTheCurrent;

  /// No description provided for @reportFilters.
  ///
  /// In en, this message translates to:
  /// **'Report filters'**
  String get reportFilters;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day: {dateText}'**
  String day(Object dateText);

  /// No description provided for @couldNotLoadTheCourierList.
  ///
  /// In en, this message translates to:
  /// **'Could not load the courier list'**
  String get couldNotLoadTheCourierList;

  /// No description provided for @courier.
  ///
  /// In en, this message translates to:
  /// **'Courier'**
  String get courier;

  /// No description provided for @allCouriers.
  ///
  /// In en, this message translates to:
  /// **'All couriers'**
  String get allCouriers;

  /// No description provided for @couriers.
  ///
  /// In en, this message translates to:
  /// **'Couriers'**
  String get couriers;

  /// No description provided for @assignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get assignments;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @failedReturned.
  ///
  /// In en, this message translates to:
  /// **'Failed/Returned'**
  String get failedReturned;

  /// No description provided for @codCollected.
  ///
  /// In en, this message translates to:
  /// **'COD collected'**
  String get codCollected;

  /// No description provided for @averageDeliveryMinutes.
  ///
  /// In en, this message translates to:
  /// **'Average delivery minutes'**
  String get averageDeliveryMinutes;

  /// No description provided for @courier2.
  ///
  /// In en, this message translates to:
  /// **'Courier #{value}'**
  String courier2(Object value);

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @active2.
  ///
  /// In en, this message translates to:
  /// **'Active: {value}'**
  String active2(Object value);

  /// No description provided for @assigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned: {value}'**
  String assigned(Object value);

  /// No description provided for @accepted2.
  ///
  /// In en, this message translates to:
  /// **'Accepted: {value}'**
  String accepted2(Object value);

  /// No description provided for @delivered2.
  ///
  /// In en, this message translates to:
  /// **'Delivered: {value}'**
  String delivered2(Object value);

  /// No description provided for @failedReturned2.
  ///
  /// In en, this message translates to:
  /// **'Failed/Returned: {value}'**
  String failedReturned2(Object value);

  /// No description provided for @averageMin.
  ///
  /// In en, this message translates to:
  /// **'Average: {value} min'**
  String averageMin(Object value);

  /// No description provided for @settleAccount.
  ///
  /// In en, this message translates to:
  /// **'Settle account'**
  String get settleAccount;

  /// No description provided for @findCourier.
  ///
  /// In en, this message translates to:
  /// **'Find courier'**
  String get findCourier;

  /// No description provided for @noDeliveriesRecordedInTheSelected.
  ///
  /// In en, this message translates to:
  /// **'No deliveries recorded in the selected period.'**
  String get noDeliveriesRecordedInTheSelected;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order #{value}'**
  String order(Object value);

  /// No description provided for @startDelivered.
  ///
  /// In en, this message translates to:
  /// **'Start: {value}\nDelivered: {value2}'**
  String startDelivered(Object value, Object value2);

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String min(Object value);

  /// No description provided for @adminSignIn.
  ///
  /// In en, this message translates to:
  /// **'Admin sign in'**
  String get adminSignIn;

  /// No description provided for @enterYourEmailOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or username'**
  String get enterYourEmailOrUsername;

  /// No description provided for @enterThePassword.
  ///
  /// In en, this message translates to:
  /// **'Enter the password'**
  String get enterThePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @theBrowserCouldNotReachThe2.
  ///
  /// In en, this message translates to:
  /// **'The browser could not reach the server. There is likely a CORS/OPTIONS error on the server.'**
  String get theBrowserCouldNotReachThe2;

  /// No description provided for @couldNotReachTheServerCheck3.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check the network and try again.'**
  String get couldNotReachTheServerCheck3;

  /// No description provided for @firebaseSettings.
  ///
  /// In en, this message translates to:
  /// **'Firebase settings'**
  String get firebaseSettings;

  /// No description provided for @fcmSettingsWarning.
  ///
  /// In en, this message translates to:
  /// **'FCM settings warning: {configWarning}'**
  String fcmSettingsWarning(Object configWarning);

  /// No description provided for @activeProjectServiceAccount.
  ///
  /// In en, this message translates to:
  /// **'Active project: {value} | Service Account: {value2}'**
  String activeProjectServiceAccount(Object value, Object value2);

  /// No description provided for @enableSendingThroughFcm.
  ///
  /// In en, this message translates to:
  /// **'Enable sending through FCM'**
  String get enableSendingThroughFcm;

  /// No description provided for @whenOffNotificationsAreOnlySaved.
  ///
  /// In en, this message translates to:
  /// **'When off, notifications are only saved inside the app'**
  String get whenOffNotificationsAreOnlySaved;

  /// No description provided for @exampleLeximegastore25c4d.
  ///
  /// In en, this message translates to:
  /// **'Example: leximegastore-25c4d'**
  String get exampleLeximegastore25c4d;

  /// No description provided for @serverPathToTheFirebaseKey.
  ///
  /// In en, this message translates to:
  /// **'Server path to the Firebase key file'**
  String get serverPathToTheFirebaseKey;

  /// No description provided for @defaultImageUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Default image URL (optional)'**
  String get defaultImageUrlOptional;

  /// No description provided for @defaultOpenMode.
  ///
  /// In en, this message translates to:
  /// **'Default open mode'**
  String get defaultOpenMode;

  /// No description provided for @homePage.
  ///
  /// In en, this message translates to:
  /// **'Home page'**
  String get homePage;

  /// No description provided for @notificationsPage.
  ///
  /// In en, this message translates to:
  /// **'Notifications page'**
  String get notificationsPage;

  /// No description provided for @insideTheApp.
  ///
  /// In en, this message translates to:
  /// **'Inside the app'**
  String get insideTheApp;

  /// No description provided for @externalLink.
  ///
  /// In en, this message translates to:
  /// **'External link'**
  String get externalLink;

  /// No description provided for @productPage.
  ///
  /// In en, this message translates to:
  /// **'Product page'**
  String get productPage;

  /// No description provided for @categoryPage.
  ///
  /// In en, this message translates to:
  /// **'Category page'**
  String get categoryPage;

  /// No description provided for @offersPage.
  ///
  /// In en, this message translates to:
  /// **'Offers page'**
  String get offersPage;

  /// No description provided for @notificationLifetimeSeconds.
  ///
  /// In en, this message translates to:
  /// **'Notification lifetime (seconds)'**
  String get notificationLifetimeSeconds;

  /// No description provided for @saving2.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving2;

  /// No description provided for @saveFirebaseSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Firebase settings'**
  String get saveFirebaseSettings;

  /// No description provided for @sendNotificationOffer.
  ///
  /// In en, this message translates to:
  /// **'Send notification / offer'**
  String get sendNotificationOffer;

  /// No description provided for @targeting.
  ///
  /// In en, this message translates to:
  /// **'Targeting'**
  String get targeting;

  /// No description provided for @allCustomers.
  ///
  /// In en, this message translates to:
  /// **'All customers'**
  String get allCustomers;

  /// No description provided for @allManagers.
  ///
  /// In en, this message translates to:
  /// **'All managers'**
  String get allManagers;

  /// No description provided for @specificUserUserId.
  ///
  /// In en, this message translates to:
  /// **'Specific user (User ID)'**
  String get specificUserUserId;

  /// No description provided for @specificDeviceDeviceId.
  ///
  /// In en, this message translates to:
  /// **'Specific device (Device ID)'**
  String get specificDeviceDeviceId;

  /// No description provided for @audience.
  ///
  /// In en, this message translates to:
  /// **'Audience'**
  String get audience;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @management.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get management;

  /// No description provided for @enterAValidUserId.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid User ID'**
  String get enterAValidUserId;

  /// No description provided for @enterTheDeviceId.
  ///
  /// In en, this message translates to:
  /// **'Enter the Device ID'**
  String get enterTheDeviceId;

  /// No description provided for @messageType.
  ///
  /// In en, this message translates to:
  /// **'Message type'**
  String get messageType;

  /// No description provided for @manualAlert.
  ///
  /// In en, this message translates to:
  /// **'Manual alert'**
  String get manualAlert;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @theTitleIsRequired.
  ///
  /// In en, this message translates to:
  /// **'The title is required'**
  String get theTitleIsRequired;

  /// No description provided for @notificationText.
  ///
  /// In en, this message translates to:
  /// **'Notification text'**
  String get notificationText;

  /// No description provided for @notificationTitleEnglish.
  ///
  /// In en, this message translates to:
  /// **'Title in English (optional)'**
  String get notificationTitleEnglish;

  /// No description provided for @notificationTextEnglish.
  ///
  /// In en, this message translates to:
  /// **'Notification text in English (optional)'**
  String get notificationTextEnglish;

  /// No description provided for @theNotificationTextIsRequired.
  ///
  /// In en, this message translates to:
  /// **'The notification text is required'**
  String get theNotificationTextIsRequired;

  /// No description provided for @openMethod.
  ///
  /// In en, this message translates to:
  /// **'Open method'**
  String get openMethod;

  /// No description provided for @productEnterId.
  ///
  /// In en, this message translates to:
  /// **'Product (enter ID)'**
  String get productEnterId;

  /// No description provided for @categoryChooseOrPasteItsLink.
  ///
  /// In en, this message translates to:
  /// **'Category (choose or paste its link)'**
  String get categoryChooseOrPasteItsLink;

  /// No description provided for @offers2.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers2;

  /// No description provided for @identifierId.
  ///
  /// In en, this message translates to:
  /// **'Identifier (ID)'**
  String get identifierId;

  /// No description provided for @orPasteTheCategoryLinkNumber.
  ///
  /// In en, this message translates to:
  /// **'Or paste the category link / number'**
  String get orPasteTheCategoryLinkNumber;

  /// No description provided for @internalExternalLink.
  ///
  /// In en, this message translates to:
  /// **'Internal/external link'**
  String get internalExternalLink;

  /// No description provided for @example123.
  ///
  /// In en, this message translates to:
  /// **'Example: 123'**
  String get example123;

  /// No description provided for @exampleHttpsLeximegaStoreSC.
  ///
  /// In en, this message translates to:
  /// **'Example: https://leximega.store/s/c/33'**
  String get exampleHttpsLeximegaStoreSC;

  /// No description provided for @exampleDealsOrHttps.
  ///
  /// In en, this message translates to:
  /// **'Example: /deals or https://...'**
  String get exampleDealsOrHttps;

  /// No description provided for @imageUrlToShowInThe.
  ///
  /// In en, this message translates to:
  /// **'Image URL to show in the notification (optional)'**
  String get imageUrlToShowInThe;

  /// No description provided for @sendPushThroughFirebase.
  ///
  /// In en, this message translates to:
  /// **'Send push through Firebase'**
  String get sendPushThroughFirebase;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get pleaseWait;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get sending;

  /// No description provided for @sendNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get sendNow;

  /// No description provided for @lastSendResult.
  ///
  /// In en, this message translates to:
  /// **'Last send result'**
  String get lastSendResult;

  /// No description provided for @savedToTheNotificationInbox.
  ///
  /// In en, this message translates to:
  /// **'Saved to the notification inbox: {stored}'**
  String savedToTheNotificationInbox(Object stored);

  /// No description provided for @targetDevicesPush.
  ///
  /// In en, this message translates to:
  /// **'Target devices (push): {targeted}'**
  String targetDevicesPush(Object targeted);

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent: {success}'**
  String sent(Object success);

  /// No description provided for @failed2.
  ///
  /// In en, this message translates to:
  /// **'Failed: {failed}'**
  String failed2(Object failed);

  /// No description provided for @providerStatus.
  ///
  /// In en, this message translates to:
  /// **'Provider status: {status}'**
  String providerStatus(Object status);

  /// No description provided for @details2.
  ///
  /// In en, this message translates to:
  /// **'Details: {value}'**
  String details2(Object value);

  /// No description provided for @noCampaignsYet.
  ///
  /// In en, this message translates to:
  /// **'No campaigns yet.'**
  String get noCampaignsYet;

  /// No description provided for @recentCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Recent campaigns'**
  String get recentCampaigns;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time: {date}'**
  String time(Object date);

  /// No description provided for @targetedSentFailed.
  ///
  /// In en, this message translates to:
  /// **'Targeted: {targeted} | Sent: {success} | Failed: {failed}'**
  String targetedSentFailed(Object targeted, Object success, Object failed);

  /// No description provided for @firebaseSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Firebase settings saved'**
  String get firebaseSettingsSaved;

  /// No description provided for @couldNotLoadTheCategoriesYou.
  ///
  /// In en, this message translates to:
  /// **'Could not load the categories. You can paste the category link or number.'**
  String get couldNotLoadTheCategoriesYou;

  /// No description provided for @chooseACategory2.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseACategory2;

  /// No description provided for @chooseACategoryFromTheList.
  ///
  /// In en, this message translates to:
  /// **'Choose a category from the list or paste a valid category link'**
  String get chooseACategoryFromTheList;

  /// No description provided for @forAProductEnterAValid.
  ///
  /// In en, this message translates to:
  /// **'For a product, enter a valid ID greater than zero'**
  String get forAProductEnterAValid;

  /// No description provided for @forAnExternalLinkEnterA.
  ///
  /// In en, this message translates to:
  /// **'For an external link, enter a URL starting with http:// or https://'**
  String get forAnExternalLinkEnterA;

  /// No description provided for @confirmBulkSend.
  ///
  /// In en, this message translates to:
  /// **'Confirm bulk send'**
  String get confirmBulkSend;

  /// No description provided for @thisNotificationWillBeSentTo.
  ///
  /// In en, this message translates to:
  /// **'This notification will be sent to a large number of users. Continue?'**
  String get thisNotificationWillBeSentTo;

  /// No description provided for @yesSend.
  ///
  /// In en, this message translates to:
  /// **'Yes, send'**
  String get yesSend;

  /// No description provided for @notificationSentAndCampaignRecorded.
  ///
  /// In en, this message translates to:
  /// **'Notification sent and campaign recorded'**
  String get notificationSentAndCampaignRecorded;

  /// No description provided for @couldNotSaveTheNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not save the notification settings right now.'**
  String get couldNotSaveTheNotificationSettings;

  /// No description provided for @notificationSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Notification settings saved.'**
  String get notificationSettingsSaved;

  /// No description provided for @couldNotLoadTheNotificationSettings2.
  ///
  /// In en, this message translates to:
  /// **'Could not load the notification settings'**
  String get couldNotLoadTheNotificationSettings2;

  /// No description provided for @anUnexpectedErrorOccurredWhileLoading.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred while loading the settings.'**
  String get anUnexpectedErrorOccurredWhileLoading;

  /// No description provided for @whenANewOrderArrivesIts.
  ///
  /// In en, this message translates to:
  /// **'When a new order arrives, its full details are sent to these email addresses automatically.'**
  String get whenANewOrderArrivesIts;

  /// No description provided for @managementEmails.
  ///
  /// In en, this message translates to:
  /// **'Management emails'**
  String get managementEmails;

  /// No description provided for @accountingEmails.
  ///
  /// In en, this message translates to:
  /// **'Accounting emails'**
  String get accountingEmails;

  /// No description provided for @youCanEnterSeveralAddressesOne.
  ///
  /// In en, this message translates to:
  /// **'You can enter several addresses (one per line, or separated by commas).'**
  String get youCanEnterSeveralAddressesOne;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save settings'**
  String get saveSettings;

  /// No description provided for @sendTestEmail.
  ///
  /// In en, this message translates to:
  /// **'Send test email'**
  String get sendTestEmail;

  /// No description provided for @theTestEmailWasSentTo.
  ///
  /// In en, this message translates to:
  /// **'The test email was sent to the addresses.'**
  String get theTestEmailWasSentTo;

  /// No description provided for @recipients.
  ///
  /// In en, this message translates to:
  /// **'{serverMessage}\nRecipients: {value}'**
  String recipients(Object serverMessage, Object value);

  /// No description provided for @couldNotSendTheTestEmail.
  ///
  /// In en, this message translates to:
  /// **'Could not send the test email right now.'**
  String get couldNotSendTheTestEmail;

  /// No description provided for @theMailProviderCheckFailedSmtp.
  ///
  /// In en, this message translates to:
  /// **'The mail provider check failed (SMTP/OAuth). Reconnect the mail account in WP Mail SMTP settings and try again.'**
  String get theMailProviderCheckFailedSmtp;

  /// No description provided for @couldNotLoadTheOrder.
  ///
  /// In en, this message translates to:
  /// **'Could not load the order: {e}'**
  String couldNotLoadTheOrder(Object e);

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummary;

  /// No description provided for @date2.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date2;

  /// No description provided for @numberOfProducts.
  ///
  /// In en, this message translates to:
  /// **'Number of products'**
  String get numberOfProducts;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer details'**
  String get customerDetails;

  /// No description provided for @products3.
  ///
  /// In en, this message translates to:
  /// **'Products ({value})'**
  String products3(Object value);

  /// No description provided for @customerNote.
  ///
  /// In en, this message translates to:
  /// **'Customer note'**
  String get customerNote;

  /// No description provided for @paymentProofShamCash.
  ///
  /// In en, this message translates to:
  /// **'Payment proof (Sham Cash)'**
  String get paymentProofShamCash;

  /// No description provided for @noPaymentReceiptUploadedYet.
  ///
  /// In en, this message translates to:
  /// **'No payment receipt uploaded yet.'**
  String get noPaymentReceiptUploadedYet;

  /// No description provided for @sendAMessageByEmail.
  ///
  /// In en, this message translates to:
  /// **'Send a message by email'**
  String get sendAMessageByEmail;

  /// No description provided for @sendOrderDetailsOnWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Send order details on WhatsApp'**
  String get sendOrderDetailsOnWhatsapp;

  /// No description provided for @deliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Delivery location'**
  String get deliveryLocation;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @building.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get building;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @coordinates2.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates2;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @assignADeliveryCourier.
  ///
  /// In en, this message translates to:
  /// **'Assign a delivery courier'**
  String get assignADeliveryCourier;

  /// No description provided for @couldNotLoadTheCurrentAssignment.
  ///
  /// In en, this message translates to:
  /// **'Could not load the current assignment.'**
  String get couldNotLoadTheCurrentAssignment;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get notAssigned;

  /// No description provided for @deliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Delivery status'**
  String get deliveryStatus;

  /// No description provided for @assignedAt.
  ///
  /// In en, this message translates to:
  /// **'Assigned at'**
  String get assignedAt;

  /// No description provided for @changeCourier.
  ///
  /// In en, this message translates to:
  /// **'Change courier'**
  String get changeCourier;

  /// No description provided for @assignToAnAvailableCourier.
  ///
  /// In en, this message translates to:
  /// **'Assign to an available courier'**
  String get assignToAnAvailableCourier;

  /// No description provided for @unassignOrder.
  ///
  /// In en, this message translates to:
  /// **'Unassign order'**
  String get unassignOrder;

  /// No description provided for @unassignThisOrderFromTheCurrent.
  ///
  /// In en, this message translates to:
  /// **'Unassign this order from the current courier?'**
  String get unassignThisOrderFromTheCurrent;

  /// No description provided for @noCouriersAreAvailableRightNow.
  ///
  /// In en, this message translates to:
  /// **'No couriers are available right now.'**
  String get noCouriersAreAvailableRightNow;

  /// No description provided for @activeOrders.
  ///
  /// In en, this message translates to:
  /// **'Active orders: {value}'**
  String activeOrders(Object value);

  /// No description provided for @orderUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Order unassigned.'**
  String get orderUnassigned;

  /// No description provided for @orderAssigned.
  ///
  /// In en, this message translates to:
  /// **'Order assigned.'**
  String get orderAssigned;

  /// No description provided for @couldNotUpdateTheAssignment.
  ///
  /// In en, this message translates to:
  /// **'Could not update the assignment: {e}'**
  String couldNotUpdateTheAssignment(Object e);

  /// No description provided for @couldNotOpenTheMapOn.
  ///
  /// In en, this message translates to:
  /// **'Could not open the map on this device.'**
  String get couldNotOpenTheMapOn;

  /// No description provided for @messageTheCustomer.
  ///
  /// In en, this message translates to:
  /// **'Message the customer'**
  String get messageTheCustomer;

  /// No description provided for @messageText.
  ///
  /// In en, this message translates to:
  /// **'Message text'**
  String get messageText;

  /// No description provided for @alsoSaveItAsANote.
  ///
  /// In en, this message translates to:
  /// **'Also save it as a note to the customer'**
  String get alsoSaveItAsANote;

  /// No description provided for @writeTheMessageText.
  ///
  /// In en, this message translates to:
  /// **'Write the message text.'**
  String get writeTheMessageText;

  /// No description provided for @messageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent.'**
  String get messageSent;

  /// No description provided for @couldNotSendTheMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not send the message: {e}'**
  String couldNotSendTheMessage(Object e);

  /// No description provided for @theCustomerPhoneNumberIsNot.
  ///
  /// In en, this message translates to:
  /// **'The customer phone number is not valid for WhatsApp.'**
  String get theCustomerPhoneNumberIsNot;

  /// No description provided for @couldNotOpenWhatsappOnThis.
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp on this device.'**
  String get couldNotOpenWhatsappOnThis;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Product code: {value}'**
  String productCode(Object value);

  /// No description provided for @quantity2.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {value} × {unitPriceLabel}'**
  String quantity2(Object value, Object unitPriceLabel);

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get confirmPayment;

  /// No description provided for @paymentConfirmedFromTheControlPanel.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed from the control panel'**
  String get paymentConfirmedFromTheControlPanel;

  /// No description provided for @rejectOrder.
  ///
  /// In en, this message translates to:
  /// **'Reject order'**
  String get rejectOrder;

  /// No description provided for @orderRejectedFromTheControlPanel.
  ///
  /// In en, this message translates to:
  /// **'Order rejected from the control panel'**
  String get orderRejectedFromTheControlPanel;

  /// No description provided for @deliverOrderCompleted.
  ///
  /// In en, this message translates to:
  /// **'Deliver order (completed)'**
  String get deliverOrderCompleted;

  /// No description provided for @orderDelivered.
  ///
  /// In en, this message translates to:
  /// **'Order delivered'**
  String get orderDelivered;

  /// No description provided for @controlPanel.
  ///
  /// In en, this message translates to:
  /// **'Control panel'**
  String get controlPanel;

  /// No description provided for @adminPage.
  ///
  /// In en, this message translates to:
  /// **'Admin page'**
  String get adminPage;

  /// No description provided for @welcome2.
  ///
  /// In en, this message translates to:
  /// **'Welcome{value}'**
  String welcome2(Object value);

  /// No description provided for @aLiveViewOfStoreAnd.
  ///
  /// In en, this message translates to:
  /// **'A live view of store and order performance.'**
  String get aLiveViewOfStoreAnd;

  /// No description provided for @todaySSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get todaySSales;

  /// No description provided for @todaySOrders.
  ///
  /// In en, this message translates to:
  /// **'Today\'s orders'**
  String get todaySOrders;

  /// No description provided for @allOrders.
  ///
  /// In en, this message translates to:
  /// **'All orders'**
  String get allOrders;

  /// No description provided for @storePerformanceIntelligence.
  ///
  /// In en, this message translates to:
  /// **'Store performance (intelligence)'**
  String get storePerformanceIntelligence;

  /// No description provided for @totalSessions.
  ///
  /// In en, this message translates to:
  /// **'Total sessions'**
  String get totalSessions;

  /// No description provided for @statusIndicators.
  ///
  /// In en, this message translates to:
  /// **'Status indicators'**
  String get statusIndicators;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @manageOrders.
  ///
  /// In en, this message translates to:
  /// **'Manage orders'**
  String get manageOrders;

  /// No description provided for @reviewStatusesAndConfirmPayments.
  ///
  /// In en, this message translates to:
  /// **'Review statuses and confirm payments.'**
  String get reviewStatusesAndConfirmPayments;

  /// No description provided for @courierReports.
  ///
  /// In en, this message translates to:
  /// **'Courier reports'**
  String get courierReports;

  /// No description provided for @trackAssignedOrdersDailyDeliveriesAnd.
  ///
  /// In en, this message translates to:
  /// **'Track assigned orders, daily deliveries and average delivery time.'**
  String get trackAssignedOrdersDailyDeliveriesAnd;

  /// No description provided for @flashOffers2.
  ///
  /// In en, this message translates to:
  /// **'Flash offers'**
  String get flashOffers2;

  /// No description provided for @scheduleTemporaryDiscountsAndCountdowns.
  ///
  /// In en, this message translates to:
  /// **'Schedule temporary discounts and countdowns.'**
  String get scheduleTemporaryDiscountsAndCountdowns;

  /// No description provided for @sectionOrder.
  ///
  /// In en, this message translates to:
  /// **'Section order'**
  String get sectionOrder;

  /// No description provided for @controlWhichHomePageSectionsShow.
  ///
  /// In en, this message translates to:
  /// **'Control which home page sections show and in what order.'**
  String get controlWhichHomePageSectionsShow;

  /// No description provided for @advertisingBanners.
  ///
  /// In en, this message translates to:
  /// **'Advertising banners'**
  String get advertisingBanners;

  /// No description provided for @manageTheImageBannersOnThe.
  ///
  /// In en, this message translates to:
  /// **'Manage the image banners on the home page.'**
  String get manageTheImageBannersOnThe;

  /// No description provided for @productCategories.
  ///
  /// In en, this message translates to:
  /// **'Product categories'**
  String get productCategories;

  /// No description provided for @manageCategoriesAndOrderTheProducts.
  ///
  /// In en, this message translates to:
  /// **'Manage categories and order the products in them.'**
  String get manageCategoriesAndOrderTheProducts;

  /// No description provided for @reviewModeration.
  ///
  /// In en, this message translates to:
  /// **'Review moderation'**
  String get reviewModeration;

  /// No description provided for @approveOrDeleteCustomerReviews.
  ///
  /// In en, this message translates to:
  /// **'Approve or delete customer reviews.'**
  String get approveOrDeleteCustomerReviews;

  /// No description provided for @sendAManualNotification.
  ///
  /// In en, this message translates to:
  /// **'Send a manual notification'**
  String get sendAManualNotification;

  /// No description provided for @sendTargetedOrGeneralAlertsTo.
  ///
  /// In en, this message translates to:
  /// **'Send targeted or general alerts to users.'**
  String get sendTargetedOrGeneralAlertsTo;

  /// No description provided for @citiesAndShipping.
  ///
  /// In en, this message translates to:
  /// **'Cities and shipping'**
  String get citiesAndShipping;

  /// No description provided for @editShippingPricesAndEnableAreas.
  ///
  /// In en, this message translates to:
  /// **'Edit shipping prices and enable areas.'**
  String get editShippingPricesAndEnableAreas;

  /// No description provided for @setTheAddressesThatReceiveNew.
  ///
  /// In en, this message translates to:
  /// **'Set the addresses that receive new orders automatically.'**
  String get setTheAddressesThatReceiveNew;

  /// No description provided for @apiConnectionCheck.
  ///
  /// In en, this message translates to:
  /// **'API connection check'**
  String get apiConnectionCheck;

  /// No description provided for @quickDiagnosisOfTheProductsAnd.
  ///
  /// In en, this message translates to:
  /// **'Quick diagnosis of the products and categories connection.'**
  String get quickDiagnosisOfTheProductsAnd;

  /// No description provided for @refreshDataNow.
  ///
  /// In en, this message translates to:
  /// **'Refresh data now'**
  String get refreshDataNow;

  /// No description provided for @leaveTheControlPanel.
  ///
  /// In en, this message translates to:
  /// **'Leave the control panel'**
  String get leaveTheControlPanel;

  /// No description provided for @todaySSummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'s summary'**
  String get todaySSummary;

  /// No description provided for @ordersToday.
  ///
  /// In en, this message translates to:
  /// **'Orders today: {todayOrdersCount}'**
  String ordersToday(Object todayOrdersCount);

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders'**
  String get noOrders;

  /// No description provided for @cancelledFailed.
  ///
  /// In en, this message translates to:
  /// **'Cancelled/Failed'**
  String get cancelledFailed;

  /// No description provided for @noOrdersAwaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'No orders awaiting verification'**
  String get noOrdersAwaitingVerification;

  /// No description provided for @ordersAwaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'{value} orders awaiting verification'**
  String ordersAwaitingVerification(Object value);

  /// No description provided for @confirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming...'**
  String get confirming;

  /// No description provided for @pleaseWait2.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get pleaseWait2;

  /// No description provided for @error2.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error2;

  /// No description provided for @rejecting.
  ///
  /// In en, this message translates to:
  /// **'Rejecting...'**
  String get rejecting;

  /// No description provided for @rejected2.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected2;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @amount2.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount2;

  /// No description provided for @paymentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt:'**
  String get paymentReceipt;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note: {value}'**
  String note(Object value);

  /// No description provided for @confirmPaymentForOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment for order #{value}?'**
  String confirmPaymentForOrder(Object value);

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @rejectPayment.
  ///
  /// In en, this message translates to:
  /// **'Reject payment'**
  String get rejectPayment;

  /// No description provided for @writeTheRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Write the rejection reason:'**
  String get writeTheRejectionReason;

  /// No description provided for @rejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason *'**
  String get rejectionReason;

  /// No description provided for @exampleTheReceiptIsUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Example: the receipt is unreadable'**
  String get exampleTheReceiptIsUnreadable;

  /// No description provided for @writeTheRejectionReasonAtLeast.
  ///
  /// In en, this message translates to:
  /// **'Write the rejection reason (at least 5 characters)'**
  String get writeTheRejectionReasonAtLeast;

  /// No description provided for @receiptForOrder.
  ///
  /// In en, this message translates to:
  /// **'Receipt for order #{orderId}'**
  String receiptForOrder(Object orderId);

  /// No description provided for @noShippingAreasAdded.
  ///
  /// In en, this message translates to:
  /// **'No shipping areas added.'**
  String get noShippingAreasAdded;

  /// No description provided for @deleteArea.
  ///
  /// In en, this message translates to:
  /// **'Delete area'**
  String get deleteArea;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{value}\"?'**
  String delete(Object value);

  /// No description provided for @editArea.
  ///
  /// In en, this message translates to:
  /// **'Edit area'**
  String get editArea;

  /// No description provided for @addArea.
  ///
  /// In en, this message translates to:
  /// **'Add area'**
  String get addArea;

  /// No description provided for @areaName.
  ///
  /// In en, this message translates to:
  /// **'Area name'**
  String get areaName;

  /// No description provided for @deliveryPrice.
  ///
  /// In en, this message translates to:
  /// **'Delivery price'**
  String get deliveryPrice;

  /// No description provided for @sortOrder.
  ///
  /// In en, this message translates to:
  /// **'Sort order'**
  String get sortOrder;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @storeIntelligence.
  ///
  /// In en, this message translates to:
  /// **'Store intelligence'**
  String get storeIntelligence;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @homeSections.
  ///
  /// In en, this message translates to:
  /// **'Home sections'**
  String get homeSections;

  /// No description provided for @quickOffers.
  ///
  /// In en, this message translates to:
  /// **'Quick offers'**
  String get quickOffers;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @categoryOrder.
  ///
  /// In en, this message translates to:
  /// **'Category order'**
  String get categoryOrder;

  /// No description provided for @management2.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get management2;

  /// No description provided for @coupons.
  ///
  /// In en, this message translates to:
  /// **'Coupons'**
  String get coupons;

  /// No description provided for @supportInbox.
  ///
  /// In en, this message translates to:
  /// **'Support inbox'**
  String get supportInbox;

  /// No description provided for @sendNotifications.
  ///
  /// In en, this message translates to:
  /// **'Send notifications'**
  String get sendNotifications;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettings;

  /// No description provided for @backToTheStore.
  ///
  /// In en, this message translates to:
  /// **'Back to the store'**
  String get backToTheStore;

  /// No description provided for @couldNotLoadTheSupportInbox2.
  ///
  /// In en, this message translates to:
  /// **'Could not load the support inbox.'**
  String get couldNotLoadTheSupportInbox2;

  /// No description provided for @noMatchingTickets.
  ///
  /// In en, this message translates to:
  /// **'No matching tickets.'**
  String get noMatchingTickets;

  /// No description provided for @searchByTicketNumberPhoneOr.
  ///
  /// In en, this message translates to:
  /// **'Search by ticket number, phone or subject'**
  String get searchByTicketNumberPhoneOr;

  /// No description provided for @awaitingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Awaiting customer'**
  String get awaitingCustomer;

  /// No description provided for @resolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get resolved;

  /// No description provided for @technical.
  ///
  /// In en, this message translates to:
  /// **'Technical'**
  String get technical;

  /// No description provided for @assignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get assignment;

  /// No description provided for @assignedToMe.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get assignedToMe;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @openTickets.
  ///
  /// In en, this message translates to:
  /// **'Open tickets'**
  String get openTickets;

  /// No description provided for @slaBreaches.
  ///
  /// In en, this message translates to:
  /// **'SLA breaches'**
  String get slaBreaches;

  /// No description provided for @averageFirstResponseMin.
  ///
  /// In en, this message translates to:
  /// **'Average first response (min)'**
  String get averageFirstResponseMin;

  /// No description provided for @averageRating.
  ///
  /// In en, this message translates to:
  /// **'Average rating'**
  String get averageRating;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread: {value}'**
  String unread(Object value);

  /// No description provided for @slaAlert.
  ///
  /// In en, this message translates to:
  /// **'SLA alert'**
  String get slaAlert;

  /// No description provided for @noteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved.'**
  String get noteSaved;

  /// No description provided for @replySent.
  ///
  /// In en, this message translates to:
  /// **'Reply sent.'**
  String get replySent;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get changesSaved;

  /// No description provided for @couldNotSaveTheChanges.
  ///
  /// In en, this message translates to:
  /// **'Could not save the changes.'**
  String get couldNotSaveTheChanges;

  /// No description provided for @internalNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Internal note saved.'**
  String get internalNoteSaved;

  /// No description provided for @closeThisTicket.
  ///
  /// In en, this message translates to:
  /// **'Close this ticket?'**
  String get closeThisTicket;

  /// No description provided for @ticketClosed.
  ///
  /// In en, this message translates to:
  /// **'Ticket closed.'**
  String get ticketClosed;

  /// No description provided for @couldNotCloseTheTicket.
  ///
  /// In en, this message translates to:
  /// **'Could not close the ticket.'**
  String get couldNotCloseTheTicket;

  /// No description provided for @conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @assignStaffMemberUserId.
  ///
  /// In en, this message translates to:
  /// **'Assign staff member (User ID)'**
  String get assignStaffMemberUserId;

  /// No description provided for @tagsCommaSeparated.
  ///
  /// In en, this message translates to:
  /// **'Tags (comma separated)'**
  String get tagsCommaSeparated;

  /// No description provided for @replyToTheCustomer.
  ///
  /// In en, this message translates to:
  /// **'Reply to the customer'**
  String get replyToTheCustomer;

  /// No description provided for @chooseASavedReply.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved reply'**
  String get chooseASavedReply;

  /// No description provided for @writeYourReplyHere.
  ///
  /// In en, this message translates to:
  /// **'Write your reply here...'**
  String get writeYourReplyHere;

  /// No description provided for @sendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get sendReply;

  /// No description provided for @sendAsNote.
  ///
  /// In en, this message translates to:
  /// **'Send as note'**
  String get sendAsNote;

  /// No description provided for @internalNotes.
  ///
  /// In en, this message translates to:
  /// **'Internal notes'**
  String get internalNotes;

  /// No description provided for @addAnInternalNoteTheCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add an internal note the customer cannot see'**
  String get addAnInternalNoteTheCustomer;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNote;

  /// No description provided for @internalNote.
  ///
  /// In en, this message translates to:
  /// **'Internal note'**
  String get internalNote;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @orderAssignmentDecision.
  ///
  /// In en, this message translates to:
  /// **'Order assignment decision'**
  String get orderAssignmentDecision;

  /// No description provided for @order2.
  ///
  /// In en, this message translates to:
  /// **'Order #{orderId}'**
  String order2(Object orderId);

  /// No description provided for @amountToCollect.
  ///
  /// In en, this message translates to:
  /// **'Amount to collect'**
  String get amountToCollect;

  /// No description provided for @expiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in'**
  String get expiresIn;

  /// No description provided for @timeExpired.
  ///
  /// In en, this message translates to:
  /// **'Time expired'**
  String get timeExpired;

  /// No description provided for @internalLink.
  ///
  /// In en, this message translates to:
  /// **'Internal link'**
  String get internalLink;

  /// No description provided for @acceptOrder.
  ///
  /// In en, this message translates to:
  /// **'Accept order'**
  String get acceptOrder;

  /// No description provided for @pickupTime.
  ///
  /// In en, this message translates to:
  /// **'Pickup time: {value}'**
  String pickupTime(Object value);

  /// No description provided for @theTimeToRespondToThis.
  ///
  /// In en, this message translates to:
  /// **'The time to respond to this assignment has expired.'**
  String get theTimeToRespondToThis;

  /// No description provided for @orderAccepted.
  ///
  /// In en, this message translates to:
  /// **'Order accepted.'**
  String get orderAccepted;

  /// No description provided for @orderRejected.
  ///
  /// In en, this message translates to:
  /// **'Order rejected.'**
  String get orderRejected;

  /// No description provided for @couldNotAutomaticallyYouCanRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not automatically {action}. You can retry manually.'**
  String couldNotAutomaticallyYouCanRetry(Object action);

  /// No description provided for @couldNotCompleteTheRequest2.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the request: {error}'**
  String couldNotCompleteTheRequest2(Object error);

  /// No description provided for @courierDashboard.
  ///
  /// In en, this message translates to:
  /// **'Courier dashboard'**
  String get courierDashboard;

  /// No description provided for @assignedOrders.
  ///
  /// In en, this message translates to:
  /// **'Assigned orders ({value})'**
  String assignedOrders(Object value);

  /// No description provided for @checkingLocation.
  ///
  /// In en, this message translates to:
  /// **'Checking location...'**
  String get checkingLocation;

  /// No description provided for @locationServiceIsOff.
  ///
  /// In en, this message translates to:
  /// **'Location service is off'**
  String get locationServiceIsOff;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location permission required'**
  String get locationPermissionRequired;

  /// No description provided for @locationPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission permanently denied'**
  String get locationPermissionPermanentlyDenied;

  /// No description provided for @couldNotCheckTheLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not check the location'**
  String get couldNotCheckTheLocation;

  /// No description provided for @locationIsReady.
  ///
  /// In en, this message translates to:
  /// **'Location is ready'**
  String get locationIsReady;

  /// No description provided for @pleaseWaitWhileWeCheckThe.
  ///
  /// In en, this message translates to:
  /// **'Please wait while we check the location permission.'**
  String get pleaseWaitWhileWeCheckThe;

  /// No description provided for @turnOnLocationServicesToSee.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services to see delivery orders.'**
  String get turnOnLocationServicesToSee;

  /// No description provided for @courierOrdersCannotBeShownWithout.
  ///
  /// In en, this message translates to:
  /// **'Courier orders cannot be shown without location permission.'**
  String get courierOrdersCannotBeShownWithout;

  /// No description provided for @thePermissionWasPermanentlyDeniedOpen.
  ///
  /// In en, this message translates to:
  /// **'The permission was permanently denied. Open the app settings and allow location.'**
  String get thePermissionWasPermanentlyDeniedOpen;

  /// No description provided for @courierWorkCannotContinueUntilLocation.
  ///
  /// In en, this message translates to:
  /// **'Courier work cannot continue until location is enabled and allowed.'**
  String get courierWorkCannotContinueUntilLocation;

  /// No description provided for @enableLocation.
  ///
  /// In en, this message translates to:
  /// **'Enable location'**
  String get enableLocation;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availability;

  /// No description provided for @totalCollected.
  ///
  /// In en, this message translates to:
  /// **'Total collected: {value}'**
  String totalCollected(Object value);

  /// No description provided for @youAreNowAvailableToReceive.
  ///
  /// In en, this message translates to:
  /// **'You are now available to receive orders.'**
  String get youAreNowAvailableToReceive;

  /// No description provided for @youAreNowUnavailableAndWill.
  ///
  /// In en, this message translates to:
  /// **'You are now unavailable and will not be assigned new orders.'**
  String get youAreNowUnavailableAndWill;

  /// No description provided for @switchToUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Switch to unavailable'**
  String get switchToUnavailable;

  /// No description provided for @switchToAvailable.
  ///
  /// In en, this message translates to:
  /// **'Switch to available'**
  String get switchToAvailable;

  /// No description provided for @noOrdersAreAssignedToYou.
  ///
  /// In en, this message translates to:
  /// **'No orders are assigned to you.'**
  String get noOrdersAreAssignedToYou;

  /// No description provided for @customer2.
  ///
  /// In en, this message translates to:
  /// **'Customer: {value}'**
  String customer2(Object value);

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @messageOnWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Message on WhatsApp'**
  String get messageOnWhatsapp;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address: {value}'**
  String address(Object value);

  /// No description provided for @amountToCollect2.
  ///
  /// In en, this message translates to:
  /// **'Amount to collect: {value} {value2}'**
  String amountToCollect2(Object value, Object value2);

  /// No description provided for @collectionConfirmedLocked.
  ///
  /// In en, this message translates to:
  /// **'Collection confirmed (locked).'**
  String get collectionConfirmedLocked;

  /// No description provided for @collectionNotConfirmedYet.
  ///
  /// In en, this message translates to:
  /// **'Collection not confirmed yet.'**
  String get collectionNotConfirmedYet;

  /// No description provided for @amountCollectedThroughShamCash.
  ///
  /// In en, this message translates to:
  /// **'Amount collected through Sham Cash'**
  String get amountCollectedThroughShamCash;

  /// No description provided for @startDelivery.
  ///
  /// In en, this message translates to:
  /// **'Start delivery'**
  String get startDelivery;

  /// No description provided for @unassign.
  ///
  /// In en, this message translates to:
  /// **'Unassign'**
  String get unassign;

  /// No description provided for @confirmPaymentCollection.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment collection'**
  String get confirmPaymentCollection;

  /// No description provided for @openNavigation.
  ///
  /// In en, this message translates to:
  /// **'Open navigation'**
  String get openNavigation;

  /// No description provided for @thisOrderIsNotCashOn.
  ///
  /// In en, this message translates to:
  /// **'This order is not cash on delivery.'**
  String get thisOrderIsNotCashOn;

  /// No description provided for @msgRequired2.
  ///
  /// In en, this message translates to:
  /// **'Required: {value} {value2}'**
  String msgRequired2(Object value, Object value2);

  /// No description provided for @collectedAmount.
  ///
  /// In en, this message translates to:
  /// **'Collected amount'**
  String get collectedAmount;

  /// No description provided for @enterTheCollectedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the collected amount.'**
  String get enterTheCollectedAmount;

  /// No description provided for @invalidAmountFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount format.'**
  String get invalidAmountFormat;

  /// No description provided for @theEnteredAmountDoesNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The entered amount does not match. Required {expectedText} {currency}, entered {submittedText} {currency}.'**
  String theEnteredAmountDoesNotMatch(
    Object expectedText,
    Object currency,
    Object submittedText,
  );

  /// No description provided for @youAreNowAvailable.
  ///
  /// In en, this message translates to:
  /// **'You are now available.'**
  String get youAreNowAvailable;

  /// No description provided for @youAreNowUnavailable.
  ///
  /// In en, this message translates to:
  /// **'You are now unavailable.'**
  String get youAreNowUnavailable;

  /// No description provided for @couldNotUpdateAvailability.
  ///
  /// In en, this message translates to:
  /// **'Could not update availability: {e}'**
  String couldNotUpdateAvailability(Object e);

  /// No description provided for @couldNotUpdateTheOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Could not update the order status: {e}'**
  String couldNotUpdateTheOrderStatus(Object e);

  /// No description provided for @unassignThisOrderFromYourselfManagement.
  ///
  /// In en, this message translates to:
  /// **'Unassign this order from yourself? Management will be notified.'**
  String get unassignThisOrderFromYourselfManagement;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @yesUnassign.
  ///
  /// In en, this message translates to:
  /// **'Yes, unassign'**
  String get yesUnassign;

  /// No description provided for @couldNotUnassign.
  ///
  /// In en, this message translates to:
  /// **'Could not unassign: {e}'**
  String couldNotUnassign(Object e);

  /// No description provided for @couldNotOpenNavigationOnThis.
  ///
  /// In en, this message translates to:
  /// **'Could not open navigation on this device.'**
  String get couldNotOpenNavigationOnThis;

  /// No description provided for @couldNotConfirmTheCollectionPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the collection. Please try again.'**
  String get couldNotConfirmTheCollectionPlease;

  /// No description provided for @amountMismatchRequiredEntered.
  ///
  /// In en, this message translates to:
  /// **'Amount mismatch. Required {expected} {currency}, entered {received} {currency}.'**
  String amountMismatchRequiredEntered(
    Object expected,
    Object currency,
    Object received,
  );

  /// No description provided for @theAmountDoesNotMatchThe.
  ///
  /// In en, this message translates to:
  /// **'The amount does not match the required value. Please review.'**
  String get theAmountDoesNotMatchThe;

  /// No description provided for @theAmountDoesNotMatchThe2.
  ///
  /// In en, this message translates to:
  /// **'The amount does not match the required value. Required {expected} {currency}.'**
  String theAmountDoesNotMatchThe2(Object expected, Object currency);

  /// No description provided for @theAmountDoesNotMatchThe3.
  ///
  /// In en, this message translates to:
  /// **'The amount does not match the required value.'**
  String get theAmountDoesNotMatchThe3;

  /// No description provided for @theDeliveryInterfaceIsNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'The delivery interface is not enabled on the server.'**
  String get theDeliveryInterfaceIsNotEnabled;

  /// No description provided for @yourAccountIsNotAllowedTo.
  ///
  /// In en, this message translates to:
  /// **'Your account is not allowed to access the courier dashboard.'**
  String get yourAccountIsNotAllowedTo;

  /// No description provided for @couldNotLoadTheCourierDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load the courier dashboard.'**
  String get couldNotLoadTheCourierDashboard;

  /// No description provided for @courierNumber.
  ///
  /// In en, this message translates to:
  /// **'Courier #{id}'**
  String courierNumber(Object id);

  /// No description provided for @announcementWord.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get announcementWord;

  /// No description provided for @greetingNameSuffix.
  ///
  /// In en, this message translates to:
  /// **', {name}'**
  String greetingNameSuffix(Object name);

  /// No description provided for @phoneWithValue.
  ///
  /// In en, this message translates to:
  /// **'Phone: {phone}'**
  String phoneWithValue(Object phone);

  /// No description provided for @electronicMethod.
  ///
  /// In en, this message translates to:
  /// **'Sham Cash online payment'**
  String get electronicMethod;

  /// No description provided for @electronicTitle.
  ///
  /// In en, this message translates to:
  /// **'Online payment'**
  String get electronicTitle;

  /// No description provided for @electronicPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get electronicPaid;

  /// No description provided for @electronicRefundPending.
  ///
  /// In en, this message translates to:
  /// **'A refund of this payment is being processed'**
  String get electronicRefundPending;

  /// No description provided for @electronicRefunded.
  ///
  /// In en, this message translates to:
  /// **'This payment was refunded'**
  String get electronicRefunded;

  /// No description provided for @electronicPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment confirmation'**
  String get electronicPending;

  /// No description provided for @electronicFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment did not complete'**
  String get electronicFailed;

  /// No description provided for @electronicExpired.
  ///
  /// In en, this message translates to:
  /// **'The payment link expired'**
  String get electronicExpired;

  /// No description provided for @electronicNoDetails.
  ///
  /// In en, this message translates to:
  /// **'No pending payment details for this order. Check My Orders.'**
  String get electronicNoDetails;

  /// No description provided for @electronicCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open the payment page on this device.'**
  String get electronicCannotOpen;

  /// No description provided for @electronicStatusError.
  ///
  /// In en, this message translates to:
  /// **'Could not check the payment. Do not pay again until the result is known.'**
  String get electronicStatusError;

  /// No description provided for @electronicOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open payment page'**
  String get electronicOpenPage;

  /// No description provided for @electronicRetry.
  ///
  /// In en, this message translates to:
  /// **'Try the payment again'**
  String get electronicRetry;

  /// No description provided for @electronicCheck.
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get electronicCheck;

  /// No description provided for @electronicResume.
  ///
  /// In en, this message translates to:
  /// **'You have an unfinished payment for order #{order}'**
  String electronicResume(Object order);

  /// No description provided for @electronicBillInfo.
  ///
  /// In en, this message translates to:
  /// **'Lexi Mega Store — the bill is valid for 10 minutes. To open ShamCash directly, use app version 2.2.5 or later'**
  String get electronicBillInfo;

  /// No description provided for @electronicOrder.
  ///
  /// In en, this message translates to:
  /// **'Order #{order}'**
  String electronicOrder(Object order);

  /// No description provided for @electronicReference.
  ///
  /// In en, this message translates to:
  /// **'Payment reference: {reference}'**
  String electronicReference(Object reference);

  /// No description provided for @electronicAdminState.
  ///
  /// In en, this message translates to:
  /// **'State: {state}'**
  String electronicAdminState(Object state);

  /// No description provided for @electronicAdminAmounts.
  ///
  /// In en, this message translates to:
  /// **'Amount: {amount} • Refunded: {refunded}'**
  String electronicAdminAmounts(Object amount, Object refunded);

  /// No description provided for @electronicRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get electronicRefund;

  /// No description provided for @electronicRefundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund amount'**
  String get electronicRefundAmount;

  /// No description provided for @electronicRefundReason.
  ///
  /// In en, this message translates to:
  /// **'Refund reason'**
  String get electronicRefundReason;

  /// No description provided for @electronicRefundConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm refund'**
  String get electronicRefundConfirm;

  /// No description provided for @electronicRefundMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount and a reason.'**
  String get electronicRefundMissing;

  /// No description provided for @electronicRefundUnknown.
  ///
  /// In en, this message translates to:
  /// **'The refund was not confirmed. Check the payment state before trying again.'**
  String get electronicRefundUnknown;

  /// No description provided for @electronicClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get electronicClose;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
