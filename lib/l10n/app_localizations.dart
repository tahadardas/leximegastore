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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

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
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
