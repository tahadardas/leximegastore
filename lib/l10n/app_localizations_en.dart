// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get switchToLightMode => 'Light mode';

  @override
  String get switchToDarkMode => 'Dark mode';

  @override
  String get contactOnWhatsapp => 'Chat with us on WhatsApp';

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
  String get homeHeaderTitle =>
      'Discover carefully selected products in every category';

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
  String get loginBiometricUnavailable =>
      'Biometric authentication is unavailable on this device.';

  @override
  String get loginBiometricFailed =>
      'Biometric authentication failed. Please try again.';

  @override
  String get loginSessionExpired =>
      'Session expired. Please sign in with password.';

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
  String get registerAddressAutoFilled =>
      'Address filled from your current location.';

  @override
  String get registerAddressFetchFailed =>
      'Failed to fetch address from location.';

  @override
  String get registerFailedGeneric =>
      'Unable to create account. Please try again.';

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
  String get ordersLoadFailed =>
      'Unable to load orders right now. Please try again.';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptyDesc =>
      'Your orders will appear here once you complete checkout.';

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
  String get paymentInfoSteps =>
      'Go back to cart then tap \"Checkout\" to continue.';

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
  String get categoriesIntro =>
      'Browse the main categories, then use the arrow to open subcategories.';

  @override
  String get categoriesMain => 'Main categories';

  @override
  String get categoriesNoChildren =>
      'No subcategories are available right now.';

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
  String get productsTryDifferentSearch =>
      'Try different terms or search for something else.';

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
  String get notificationsPermissionBody =>
      'Notifications keep you updated about orders and delivery status in real time.';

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
  String get notificationsDecisionFailed =>
      'The action could not be completed. Please try again.';

  @override
  String get notificationsDecisionNoProof =>
      'A ShamCash order cannot be approved before a payment receipt is uploaded.';

  @override
  String get notificationsDecisionUnauthorized =>
      'Your admin session has expired. Please sign in again.';

  @override
  String get notificationsDecisionValidationFailed =>
      'The order could not be approved because its data is incomplete or inconsistent.';

  @override
  String get notificationsDecisionServerUnavailable =>
      'The order service is currently unavailable. Please try again later.';

  @override
  String get notificationsDecisionInvalidOrder =>
      'The order number is invalid.';

  @override
  String get notificationsEmpty => 'No notifications yet.';

  @override
  String get notificationsAdminEmpty => 'No admin notifications yet.';

  @override
  String get notificationsCachedHint =>
      'Showing cached notifications. Pull down to refresh.';

  @override
  String get cartTitle => 'Shopping cart';

  @override
  String get cartClearAction => 'Clear cart';

  @override
  String get cartLoadError =>
      'Could not load the cart right now. Please try again.';

  @override
  String get cartClearConfirm =>
      'Do you want to remove all products from the cart?';

  @override
  String get cartClearConfirmAction => 'Clear';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptySubtitle =>
      'Start shopping and add the products you like.';

  @override
  String get cartStartShopping => 'Start shopping';

  @override
  String get cartItemRemoved => 'Product removed from the cart';

  @override
  String get commonRemove => 'Remove';

  @override
  String cartSubtotalItems(Object count) {
    return 'Subtotal ($count items)';
  }

  @override
  String get cartDiscountValue => 'Discount';

  @override
  String get commonShipping => 'Shipping';

  @override
  String get cartShippingAtCheckout => 'Calculated at checkout';

  @override
  String get commonTotal => 'Total';

  @override
  String get cartCheckout => 'Place order';

  @override
  String cartCouponApplied(Object code) {
    return 'Coupon code: $code';
  }

  @override
  String get cartCouponRemove => 'Remove coupon';

  @override
  String get cartCouponHint => 'Enter coupon code';

  @override
  String get cartCouponSuccess => 'Coupon applied successfully!';

  @override
  String get cartCouponError =>
      'Could not apply the coupon right now. Please try again.';

  @override
  String get commonApply => 'Apply';

  @override
  String get checkoutSelectCityFirst => 'Please select a shipping city first.';

  @override
  String get checkoutInvalidCityId => 'Invalid shipping city.';

  @override
  String get checkoutLocationSet =>
      'Delivery location detected. You can edit the address fields manually.';

  @override
  String get checkoutLocationFailed =>
      'Could not detect your current location. Please enter the address manually.';

  @override
  String get checkoutLocationUnavailable => 'Location unavailable';

  @override
  String get checkoutLocationBlockedTitle => 'Location permission blocked';

  @override
  String get checkoutLocationBlockedBody =>
      'Location permission was permanently denied. You can continue manually or open settings.';

  @override
  String get checkoutOpenSettings => 'Open settings';

  @override
  String get checkoutLocationServicesOffTitle => 'Location services are off';

  @override
  String get checkoutLocationServicesOffBody =>
      'Please enable location services to use GPS address detection. You can also enter the address manually.';

  @override
  String get checkoutEnableGps => 'Enable GPS';

  @override
  String get checkoutLocationDeniedTitle => 'Location permission denied';

  @override
  String get checkoutLocationDeniedBody =>
      'We use your location to speed up delivery. You can grant permission or continue entering the address manually.';

  @override
  String get commonClose => 'Close';

  @override
  String get commonFieldRequired => 'This field is required';

  @override
  String get checkoutStepReviewCart => '1) Review cart';

  @override
  String checkoutQuantity(Object qty) {
    return 'Quantity: $qty';
  }

  @override
  String checkoutSubtotalLine(Object amount) {
    return 'Subtotal: $amount';
  }

  @override
  String get checkoutStepCity => '2) Select city';

  @override
  String get checkoutCitiesError => 'Could not load cities.';

  @override
  String get checkoutNoCities => 'No cities available right now.';

  @override
  String get checkoutShippingCity => 'Shipping city';

  @override
  String get checkoutShippingCostLabel => 'Shipping cost: ';

  @override
  String get checkoutStepRecipient => '3) Recipient details';

  @override
  String get checkoutDeliveryLocation => 'Delivery location';

  @override
  String get checkoutLocationHint =>
      'We use your location to speed up delivery.';

  @override
  String get checkoutFirstName => 'First name';

  @override
  String get checkoutLastName => 'Last name';

  @override
  String get checkoutPhone => 'Phone number';

  @override
  String get checkoutPhoneRequired => 'Phone number is required';

  @override
  String get checkoutPhoneInvalid => 'Enter a valid phone number';

  @override
  String get checkoutStreet => 'Street';

  @override
  String get checkoutAddressDetails => 'Address details (optional)';

  @override
  String get checkoutDistrict => 'District / area (optional)';

  @override
  String get checkoutBuilding => 'Building / landmark (optional)';

  @override
  String get checkoutPostalCode => 'Postal code (optional)';

  @override
  String get checkoutDeliveryNotes => 'Delivery notes (optional)';

  @override
  String get checkoutStepPayment => '4) Payment method';

  @override
  String get checkoutCod => 'Cash on delivery';

  @override
  String get checkoutShamCash => 'ShamCash';

  @override
  String get commonSubtotal => 'Subtotal';

  @override
  String get orderSuccessTitle => 'Order placed successfully!';

  @override
  String orderSuccessNumber(Object id) {
    return 'Order number: #$id';
  }

  @override
  String get orderSuccessBody =>
      'Your order will be delivered soon.\nCash on delivery.';

  @override
  String get orderTrack => 'Track order';

  @override
  String get orderReceipt => 'Order receipt';

  @override
  String get commonBackHome => 'Back to home';

  @override
  String get myOrdersRefreshFailed =>
      'Could not refresh orders now. Showing the last available version.';

  @override
  String get orderStatusAwaitingPayment => 'Awaiting payment verification';

  @override
  String get orderStatusAwaitingVerification => 'Awaiting verification';

  @override
  String get orderStatusProcessing => 'Processing';

  @override
  String get orderStatusShipped => 'Shipped';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusCompleted => 'Completed';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderStatusFailed => 'Failed';

  @override
  String get orderStatusRefunded => 'Refunded';

  @override
  String get checkoutGpsCoordinates => 'GPS coordinates';

  @override
  String get productDetailsTitle => 'Product details';

  @override
  String get commonShare => 'Share';

  @override
  String get commonFavorites => 'Favorites';

  @override
  String get productLoadError => 'Could not load product details right now.';

  @override
  String productDiscountPercent(Object percent) {
    return '$percent% off';
  }

  @override
  String productRatingSummary(Object rating, Object count) {
    return '$rating ($count reviews)';
  }

  @override
  String get productChooseVariant => 'Choose product type';

  @override
  String get productOptionsUnavailable =>
      'Product options are currently unavailable.';

  @override
  String get productOptionsLoadError =>
      'Could not load product options right now.';

  @override
  String get productYouMayLike => 'Products you may like';

  @override
  String get productLoginToComment => 'Please sign in to add a comment';

  @override
  String get productDescription => 'Description';

  @override
  String get productCustomerReviews => 'Customer reviews';

  @override
  String get productAddReview => 'Add your review';

  @override
  String get productLoginToReview => 'Sign in to review';

  @override
  String get productNoReviews => 'No reviews yet.';

  @override
  String get productReviewsLoadError => 'Could not load reviews right now.';

  @override
  String get productSimilar => 'Similar products';

  @override
  String get productSimilarLoadError =>
      'Could not load similar products right now.';

  @override
  String get productNoSimilar => 'No similar products right now.';

  @override
  String get productLoadingOptions => 'Loading options';

  @override
  String get productOptionsLoadFailedShort => 'Could not load options';

  @override
  String get productOutOfStock => 'Out of stock';

  @override
  String get productSelectType => 'Select type';

  @override
  String get productPriceUnavailable => 'Price unavailable';

  @override
  String get productAddToCart => 'Add to cart';

  @override
  String get productViewCart => 'View cart';

  @override
  String get productSelectBeforeAdd =>
      'Please select the required type or color before adding to cart.';

  @override
  String get productOptionUnavailable =>
      'This option is currently unavailable.';

  @override
  String get productUnavailable => 'This product is currently unavailable.';

  @override
  String get productShareCopied =>
      'Could not open the share sheet; the product link was copied instead.';

  @override
  String get productShareFailed =>
      'Could not share the product right now. Please try again.';

  @override
  String get loginRequiredTitle => 'Sign-in required';

  @override
  String get productLoginToRateBody =>
      'Please sign in to add a review for this product.';

  @override
  String get commonSignIn => 'Sign in';

  @override
  String get commonLater => 'Later';

  @override
  String get productReviewSubmitFailed =>
      'Could not submit the review right now. Please try later.';

  @override
  String get productReviewSubmitted =>
      'Your review was submitted successfully.';

  @override
  String get productAddNewReview => 'Add a new review';

  @override
  String get productWriteComment => 'Write your comment about the product';

  @override
  String get productCommentRequired => 'Please write a comment';

  @override
  String get commonSend => 'Send';

  @override
  String productSave(Object amount) {
    return 'Save $amount';
  }

  @override
  String get productDiscountLabel => 'Discount';

  @override
  String get productPriceMayChange =>
      'Price is unavailable now and may change after choosing the product type or quantity.';

  @override
  String get productChooseAttribute => 'Choose attribute';

  @override
  String get productChooseSuitableType => 'Choose the suitable type';

  @override
  String get trustSecurePayment => '100% secure payment';

  @override
  String trustFreeShippingOver(Object amount) {
    return 'Free shipping over $amount';
  }

  @override
  String get trustFreeShippingQualified =>
      'Great! You now qualify for free shipping.';

  @override
  String trustFreeShippingLeft(Object amount) {
    return 'Add $amount more to get free shipping.';
  }

  @override
  String orderDetailsTitleNumber(Object number) {
    return 'Order details #$number';
  }

  @override
  String commonErrorWithDetails(Object error) {
    return 'An error occurred: $error';
  }

  @override
  String get orderDetailsTitle => 'Order details';

  @override
  String get orderInvalidNumber => 'Invalid order number.';

  @override
  String orderDetailsLoadError(Object error) {
    return 'Could not load order details: $error';
  }

  @override
  String get orderShareTracking => 'Share order tracking';

  @override
  String get orderStatusTitle => 'Order status';

  @override
  String get orderDate => 'Order date';

  @override
  String get orderInvoiceNumber => 'Invoice number';

  @override
  String orderProductsCount(Object count) {
    return 'Products ($count)';
  }

  @override
  String orderItemDiscount(Object amount) {
    return 'Discount: $amount';
  }

  @override
  String get orderShippingCost => 'Shipping cost';

  @override
  String get orderGrandTotal => 'Grand total';

  @override
  String get orderConfirmReceived => 'Order received successfully';

  @override
  String get orderRejectReceipt => 'Reject order receipt';

  @override
  String get orderViewInvoice => 'View e-invoice';

  @override
  String get orderExportPdf => 'Export as PDF';

  @override
  String get orderReorder => 'Reorder these products';

  @override
  String get orderReorderAdded => 'All products were added to the cart';

  @override
  String get orderConfirmReceiptTitle => 'Confirm receipt';

  @override
  String get orderConfirmReceiptBody =>
      'Are you sure you received the order successfully?';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get orderReceiptConfirmed => 'Order receipt confirmed';

  @override
  String get orderRejectReasonPrompt =>
      'Please state the reason for rejecting the order (required):';

  @override
  String get orderRejectReasonHint =>
      'e.g. damaged products, incomplete order...';

  @override
  String get orderRejectReasonRequired => 'Please enter the rejection reason';

  @override
  String get orderRejectConfirm => 'Confirm rejection';

  @override
  String get orderRejectRecorded => 'Order rejection recorded';

  @override
  String orderExportFailed(Object error) {
    return 'Could not export the invoice: $error';
  }

  @override
  String get trackReceived => 'Received';

  @override
  String get trackConfirmed => 'Confirmed';

  @override
  String get trackPreparing => 'Preparing';

  @override
  String get trackReadyToShip => 'Ready to ship';

  @override
  String get trackOutForDelivery => 'Out for delivery';

  @override
  String get trackDelivered => 'Delivered';

  @override
  String get trackEnterOrderNumber => 'Please enter the order number.';

  @override
  String get trackAccepted => 'Your order was accepted and will be prepared.';

  @override
  String get trackRejected =>
      'The order was rejected. Check the order details or contact support.';

  @override
  String get trackNotFound => 'Order not found.';

  @override
  String get trackTooManyAttempts => 'Too many attempts. Please try later.';

  @override
  String get trackRefreshFailed =>
      'Could not refresh the order status right now.';

  @override
  String get trackNoData => 'No data to display.';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String trackOrderNumber(Object number) {
    return 'Order #$number';
  }

  @override
  String get trackStages => 'Order stages';

  @override
  String get trackInProgressNow => 'In progress now';

  @override
  String get trackUpdateDetails => 'Update details';

  @override
  String get trackNoUpdates => 'No updates yet.';

  @override
  String get trackMessages => 'Order messages';

  @override
  String get trackDeliveryFailed => 'Delivery failed';

  @override
  String get trackReturned => 'Returned';

  @override
  String get trackAcceptedShort => 'Accepted';

  @override
  String get trackRejectedShort => 'Rejected';

  @override
  String get trackAwaitingDecision => 'Awaiting decision';

  @override
  String get authPassword => 'Password';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get accountMyAccount => 'My account';

  @override
  String get accountManage => 'Manage your account';

  @override
  String get accountSignInOrCreate => 'Sign in or create a new account';

  @override
  String get authSignInFailedRetry => 'Could not sign in. Please try again.';

  @override
  String get authLastName => 'Last name';

  @override
  String get authPhoneInvalid => 'Invalid phone number';

  @override
  String get authAddressOptional => 'Address (optional)';

  @override
  String get authCityOptional => 'City (optional)';

  @override
  String get authPasswordMin6 => 'Password must be at least 6 characters';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authPasswordsMismatch => 'Passwords do not match';

  @override
  String get authRegisterFailedRetry =>
      'Could not create the account. Please try again.';

  @override
  String get authAddress => 'Address';

  @override
  String get authCity => 'City';

  @override
  String get authUserLoginTitle => 'User sign in';

  @override
  String get authIdentifierLabel => 'Email, username or phone number';

  @override
  String get authIdentifierRequired => 'Please enter your email or username';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authPasswordRequired => 'Password is required';

  @override
  String get authNoAccountCreate => 'Don\'t have an account? Create a new one';

  @override
  String get authSignInFailed => 'Sign in failed, please try again.';

  @override
  String get authServerUnreachable =>
      'Could not reach the server. Check your network.';

  @override
  String get authEmail => 'Email';

  @override
  String get authEmailRequired => 'Please enter your email';

  @override
  String get authEmailInvalid => 'Invalid email address';

  @override
  String get authVerificationCode => 'Verification code';

  @override
  String get authCodeRequired => 'Please enter the verification code';

  @override
  String get authCode6Digits => 'The verification code has 6 digits';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authEnterPassword => 'Please enter the password';

  @override
  String get authPleaseConfirmPassword => 'Please confirm the password';

  @override
  String get authPasswordsMismatchPlural => 'Passwords do not match';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authEnterVerificationCode => 'Enter the verification code';

  @override
  String get authNewPasswordTitle => 'New password';

  @override
  String get authForgotStep0 =>
      'Enter your email and we\'ll send you a verification code';

  @override
  String get authForgotStep1 => 'Enter the 6-digit code we sent to your email';

  @override
  String get authForgotStep2 => 'Enter your new password';

  @override
  String get authSendCode => 'Send verification code';

  @override
  String get authVerify => 'Verify';

  @override
  String get authSetPassword => 'Set password';

  @override
  String get authCodeSent => 'A verification code was sent to your email';

  @override
  String get authPasswordChanged =>
      'Password changed successfully. You can sign in now.';

  @override
  String get commonGenericError => 'Something went wrong. Please try again.';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileMyOrders => 'My orders';

  @override
  String get profileTrackOrder => 'Track an order';

  @override
  String get profileSupport => 'Support';

  @override
  String get profileUpdateData => 'Update details';

  @override
  String get profileUpdateDataSubtitle =>
      'Edit your address, phone number and account details';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteAccountSubtitle =>
      'Permanently request account deletion from the server';

  @override
  String get profileSignInSubtitle =>
      'Sign in to use your saved details when ordering';

  @override
  String get profileRegisterSubtitle =>
      'Register a new account if you don\'t have one';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSignOutSubtitle => 'End the current session';

  @override
  String get profileSignedOut => 'Signed out.';

  @override
  String get profileDeleteWarning =>
      'Deleting the account is permanent and may result in losing account data and related orders. Deletion cannot be done locally only and must be confirmed by the server.';

  @override
  String get commonContinue => 'Continue';

  @override
  String get profileAccountDeleted => 'Account deleted and signed out.';

  @override
  String get profileDeleteFailed =>
      'Could not delete the account right now. Try later or contact support.';

  @override
  String get profileDeleteConfirmTitle => 'Confirm account deletion';

  @override
  String get profileAccountData => 'Account details';

  @override
  String get profileName => 'Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileNotAdded => 'Not added';

  @override
  String get profileSecurity => 'Security';

  @override
  String get profileSignInFirst => 'Sign in first';

  @override
  String get profileLockEnabled => 'Enabled - tap to manage';

  @override
  String get profileLockDisabled => 'Disabled - tap to enable';

  @override
  String get profileAppLock => 'App lock';

  @override
  String get profileChangePhoto => 'Change profile photo';

  @override
  String get profileDisplayName => 'Display name';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileUseMyLocation => 'Use my current location';

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get profileAddressFilled =>
      'Address filled from your current location.';

  @override
  String get profileSaved => 'Changes saved successfully.';

  @override
  String get profilePhotoUpdated => 'Profile photo updated.';

  @override
  String get authEmailRequiredShort => 'Email is required';

  @override
  String get authEmailInvalidShort => 'Invalid email';

  @override
  String get profileUpdateFailed =>
      'Could not update your details. Please try again.';

  @override
  String get searchClearHistoryTitle => 'Clear search history';

  @override
  String get searchClearHistoryBody => 'Delete all recent searches?';

  @override
  String get searchClearAll => 'Clear all';

  @override
  String get commonBack => 'Back';

  @override
  String get searchHint => 'Search for products...';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchNoRecent => 'No recent searches yet.';

  @override
  String get searchTrending => 'Trending';

  @override
  String get searchMin2Chars =>
      'Type at least 2 characters to see suggestions.';

  @override
  String get searchSuggestionsError => 'Could not load suggestions right now.';

  @override
  String searchNoResultsFor(Object query) {
    return 'No results for \"$query\"';
  }

  @override
  String get searchTryDifferent => 'Try different search words';

  @override
  String get searchSuggestions => 'Search suggestions';

  @override
  String get searchProducts => 'Products';

  @override
  String get searchLoadMore => 'Load more';

  @override
  String get searchShowAllResults => 'Show all results';

  @override
  String get searchCategories => 'Categories';

  @override
  String get searchNoResultsTryAgain =>
      'No results found. Try a different word.';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortPriceLowHigh => 'Price: low to high';

  @override
  String get sortPriceHighLow => 'Price: high to low';

  @override
  String get sortTopRated => 'Top rated';

  @override
  String get sortOnSale => 'On sale';

  @override
  String get sortMostRelevant => 'Most relevant';

  @override
  String searchFilterLabel(Object label) {
    return 'Filter: $label';
  }

  @override
  String get cardUnavailableToBuy =>
      'This product is currently unavailable for purchase';

  @override
  String get cardAddToCartFailed =>
      'Could not add the product to the cart right now. Please try again.';

  @override
  String get cardPrice => 'Price';

  @override
  String get cardComments => 'Comments';

  @override
  String get cardTrending => 'Trending';

  @override
  String get variationPickTitle => 'Choose color / variation';

  @override
  String get variationNone =>
      'Sorry, no variations are currently available for these products.';

  @override
  String get addToCart => 'Add to cart';

  @override
  String variationFetchError(Object error) {
    return 'Error fetching data: $error';
  }

  @override
  String get addToCartSelectOptions => 'Select options';

  @override
  String get addToCartInCart => 'In cart';

  @override
  String get errorTechnicalDetails => 'Technical details (for developers)';

  @override
  String orderShareStatus(Object status) {
    return 'Status: $status';
  }

  @override
  String orderShareDate(Object date) {
    return 'Date: $date';
  }

  @override
  String orderShareItemCount(Object count) {
    return 'Number of products: $count';
  }

  @override
  String orderShareSubtotal(Object amount) {
    return 'Subtotal: $amount';
  }

  @override
  String orderShareShipping(Object amount) {
    return 'Shipping cost: $amount';
  }

  @override
  String orderShareTotal(Object amount) {
    return 'Grand total: $amount';
  }

  @override
  String get orderShareProducts => 'Products:';

  @override
  String get orderShareNoProducts => '- No products in this order';

  @override
  String get commonProduct => 'Product';

  @override
  String orderShareMoreItems(Object count) {
    return '- ... and $count more products';
  }

  @override
  String orderShareTrackSubject(Object id) {
    return 'Track order #$id';
  }

  @override
  String orderShareTrackText(Object url) {
    return 'Track your order: $url';
  }

  @override
  String invoiceShareText(Object url) {
    return 'Invoice: $url';
  }

  @override
  String invoiceShareSubject(Object id) {
    return 'Order invoice #$id';
  }

  @override
  String ticketShareText(Object url) {
    return 'Support ticket: $url';
  }

  @override
  String ticketShareSubject(Object id) {
    return 'Support ticket #$id';
  }

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get orderStatusPending => 'Pending';

  @override
  String get orderStatusOutForDelivery => 'Out for delivery';

  @override
  String get youMayAlsoLike => 'You may also like';

  @override
  String get pickedForYou => 'Picked for you';

  @override
  String categoryProductCount(Object count) {
    return '$count products';
  }

  @override
  String get categoryCollapse => 'Hide subcategories';

  @override
  String get categoryExpand => 'Show subcategories';

  @override
  String get trackEnterOrderLabel => 'Enter the order number';

  @override
  String get trackOrderNumberRequired => 'Please enter the order number';

  @override
  String get trackOrderNumberInvalid => 'Invalid order number';

  @override
  String get trackAction => 'Track';

  @override
  String get trackFailed =>
      'Could not track the order. Check the number and try again.';

  @override
  String get pendingOrdersTitle => 'Pending orders';

  @override
  String get pendingOrderSent => 'Your order was sent successfully';

  @override
  String get pendingOrderInfo =>
      'Your order will appear in the pending orders page until the payment is verified by the administration.';

  @override
  String get pendingOrderNotify =>
      'You will be notified as soon as a decision is made (accepted or rejected).';

  @override
  String get pendingOrderViewStatus => 'View order status';

  @override
  String get commonBackToHome => 'Back to home';

  @override
  String get productsLoadError => 'Could not load products right now.';

  @override
  String get productsEmpty => 'No products right now';

  @override
  String get productsEmptySectionSoon =>
      'Products will be added to this section soon.';

  @override
  String get alertSuccess => 'Success';

  @override
  String get alertError => 'Error';

  @override
  String get alertWarning => 'Warning';

  @override
  String get alertInfo => 'Info';

  @override
  String get alertOk => 'OK';

  @override
  String get alertLoading => 'Loading...';

  @override
  String get errorUnexpected => 'An unexpected error occurred.';

  @override
  String get errorNoInternet => 'No internet connection.';

  @override
  String get errorSlowConnection => 'The connection is slow. Please try again.';

  @override
  String get errorLoginRequired => 'Please sign in to continue.';

  @override
  String get errorContentUnavailable => 'The requested content is unavailable.';

  @override
  String get errorServer => 'A server error occurred. Please try later.';

  @override
  String get errorItemNotFound => 'The requested item was not found.';

  @override
  String get errorInvalidData => 'The entered data is invalid.';

  @override
  String get errorServiceUnavailable =>
      'The service is currently unavailable. Please try later.';

  @override
  String get lockForcedLogout =>
      'You were signed out due to repeated failed attempts.';

  @override
  String get lockBiometricBlocked =>
      'Biometrics are temporarily blocked. Use your PIN.';

  @override
  String get lockBiometricFailed =>
      'Fingerprint not recognized. Try again or use your PIN.';

  @override
  String get lockEnterPin => 'Enter PIN';

  @override
  String get lockUnlockSubtitle => 'To unlock the app and continue';

  @override
  String lockCooldown(Object seconds) {
    return 'Too many attempts — wait $seconds seconds';
  }

  @override
  String get lockWrongPin => 'Incorrect PIN';

  @override
  String get lockUseBiometric => 'Sign in with fingerprint';

  @override
  String get lockForgotPin => 'Forgot PIN?';

  @override
  String get reauthEnterPassword => 'Please enter your password.';

  @override
  String get reauthNoAccount => 'No account is currently signed in.';

  @override
  String get reauthWrongPassword => 'Incorrect password. Please try again.';

  @override
  String get reauthTitle => 'Re-verify';

  @override
  String get reauthSubtitle =>
      'Enter your account password to recreate your PIN.';

  @override
  String get shamStoreName => 'Lexi Mega Store';

  @override
  String get shamInstructions =>
      'Write the order number in the transfer notes, then upload the receipt photo.';

  @override
  String get shamNoticeTitle => 'Notice';

  @override
  String get shamNoticeBody =>
      'If you do not upload the payment proof now, your order is saved in the side menu under the \"Incomplete ShamCash\" page.';

  @override
  String get shamConfigLoadFailed =>
      'Could not load ShamCash settings right now.';

  @override
  String get shamPhoneRequired =>
      'Phone number is required before uploading the payment proof.';

  @override
  String get shamUploadSuccess => 'Payment proof uploaded successfully.';

  @override
  String get shamUploadFailed =>
      'Could not upload the payment proof right now. Please try again.';

  @override
  String get shamUploadInProgress =>
      'The payment proof for this order is already being uploaded.';

  @override
  String get shamPaymentTitle => 'Pay with ShamCash';

  @override
  String get shamConfigLoadFailedShort => 'Could not load ShamCash settings.';

  @override
  String get shamQrUnavailable => 'QR is currently unavailable';

  @override
  String get shamOrderNumberCopied => 'Order number copied';

  @override
  String get shamBarcodeText =>
      'Barcode text (copy it and paste it in ShamCash)';

  @override
  String get shamCopyBarcode => 'Copy barcode';

  @override
  String get shamBarcodeCopied => 'Barcode text copied';

  @override
  String get shamPaymentProof => 'Payment proof';

  @override
  String get shamUploadReceipt => 'Upload receipt photo';

  @override
  String get shamChangeImage => 'Change image';

  @override
  String get shamSendReceipt => 'Send receipt';

  @override
  String get supportTicketsTitle => 'Support tickets';

  @override
  String get supportNoTicketsNow => 'No tickets right now';

  @override
  String get supportCreateNewTicket => 'Create a new ticket';

  @override
  String get commonCustomer => 'Customer';

  @override
  String get supportMyTickets => 'My tickets';

  @override
  String get supportCreateTicket => 'Create ticket';

  @override
  String supportTicketNumber(Object id) {
    return 'Ticket #$id';
  }

  @override
  String get supportNoTicketsYet => 'No tickets yet';

  @override
  String get supportCreateHint =>
      'Create a new ticket and we will reply as soon as possible.';

  @override
  String get legalConsentTitle => 'Agree to the terms and privacy policy';

  @override
  String get legalConsentIntro =>
      'Before using the app, we need your consent on how we handle the data required to run the store and serve orders.';

  @override
  String get legalDataCollectedTitle => 'Data we may collect';

  @override
  String get legalDataCollectedBody =>
      'Name, phone number, address, city, order data, cart, favorites, payment data or proof of payment when needed, device notification token, and technical data and error logs to improve stability.';

  @override
  String get legalDataWhyTitle => 'Why we collect data';

  @override
  String get legalDataWhyBody =>
      'Creating the account, completing orders, delivery, support, order-related notifications, improving performance, preventing errors, and securing the account.';

  @override
  String get legalPasswordTitle => 'Password and session';

  @override
  String get legalPasswordBody =>
      'The password is never shown inside the app, and the session is handled using secure tokens.';

  @override
  String get legalLocationTitle => 'Location';

  @override
  String get legalLocationBody =>
      'We only request the location when you choose to use my location to fill in the address.';

  @override
  String get legalAgreeContinue => 'I agree and continue';

  @override
  String get legalPrivacyPolicy => 'Privacy policy';

  @override
  String get legalTermsOfUse => 'Terms of use';

  @override
  String get legalHubTitle => 'Terms and privacy';

  @override
  String get legalHubIntro =>
      'You can review the app terms of use and privacy policy at any time.';

  @override
  String get legalPrivacySubtitle =>
      'What data we collect, why, and how we protect it';

  @override
  String get legalTermsSubtitle =>
      'Rules for using the app, orders, payment and delivery';

  @override
  String get badgeNewArrival => 'New arrival';

  @override
  String get badgeBestSeller => 'Best seller';

  @override
  String get badgeTrendingNow => 'Trending now';

  @override
  String get badgePopular => 'Popular';

  @override
  String get quickOffersTitle => 'Flash offers';

  @override
  String get quickOffersEnded => 'Ended';

  @override
  String quickOffersEndsIn(Object duration) {
    return 'Ends in $duration';
  }

  @override
  String get shippingCitiesLoadFailed => 'Failed to load cities';

  @override
  String get shippingNoCities => 'No cities available';

  @override
  String get shippingSelectCity => 'Select city';

  @override
  String get deepLinkOpening => 'Opening the product page...';

  @override
  String get deepLinkOpenFailedShort =>
      'Could not open the product from the link.';

  @override
  String get deepLinkInvalid => 'The product link is invalid.';

  @override
  String get deepLinkNotFound => 'We could not find this product.';

  @override
  String get deepLinkOpenFailed =>
      'Could not open the product from the link right now.';

  @override
  String get ticketCatShipping => 'Shipping';

  @override
  String get ticketCatPayment => 'Payment';

  @override
  String get ticketCatTechnical => 'Technical issue';

  @override
  String get ticketCatOther => 'Other';

  @override
  String get ticketPriLow => 'Low';

  @override
  String get ticketPriMedium => 'Medium';

  @override
  String get ticketPriHigh => 'High';

  @override
  String get ticketPriUrgent => 'Urgent';

  @override
  String get ticketCreateFailed => 'Could not create the ticket right now.';

  @override
  String get ticketCreated => 'Ticket created successfully';

  @override
  String get ticketContactSupport => 'Contact support';

  @override
  String get ticketNameInvalid => 'Please enter a valid name';

  @override
  String get ticketPhoneInvalid => 'Please enter a valid phone number';

  @override
  String get ticketEmailOptional => 'Email (optional)';

  @override
  String get ticketSubject => 'Issue title';

  @override
  String get ticketSubjectRequired => 'Issue title is required';

  @override
  String get ticketDetails => 'Issue details';

  @override
  String get ticketDetailsHint => 'Write clear details about the issue...';

  @override
  String get ticketDetailsMin =>
      'Please write the issue details (at least 10 characters).';

  @override
  String get ticketType => 'Issue type';

  @override
  String get ticketPriority => 'Priority';

  @override
  String get ticketCatGeneral => 'General inquiry';

  @override
  String get ticketCatBilling => 'Billing and payments';

  @override
  String get ticketCatOrders => 'Orders and shipping';

  @override
  String get errorUnexpectedShort => 'An unexpected error occurred';

  @override
  String get ticketSubjectHint => 'Summarize the issue in a few words';

  @override
  String get ticketSubjectRequiredPlease => 'Please enter the issue title';

  @override
  String get ticketSubjectShort => 'The title is too short';

  @override
  String get ticketCategory => 'Category';

  @override
  String get ticketDetailsHint2 => 'Explain the issue in detail...';

  @override
  String get ticketDetailsRequired => 'Please enter the issue details';

  @override
  String get ticketDetailsMoreDetail =>
      'Please write a more detailed description (at least 10 characters)';

  @override
  String get ticketCreateAction => 'Create ticket';

  @override
  String get ticketAccessLogin =>
      'Could not access the ticket. Please sign in and try again.';

  @override
  String get ticketLoadFailed => 'Could not load the ticket.';

  @override
  String get ticketNewReply => 'New reply from support';

  @override
  String get ticketAccessFailed => 'Could not access the ticket.';

  @override
  String get ticketSendFailed => 'Could not send the message.';

  @override
  String get ticketAttachmentUploaded => 'Attachment uploaded successfully.';

  @override
  String get ticketAttachmentFailed => 'Could not upload the attachment.';

  @override
  String get ticketClosedRated => 'Ticket closed and rating saved.';

  @override
  String get ticketRatingFailed => 'Could not submit the rating right now.';

  @override
  String get ticketSupportTicket => 'Support ticket';

  @override
  String get ticketDataLoadFailed => 'Could not load the ticket data.';

  @override
  String get ticketCloseAndRate => 'Close ticket and rate support';

  @override
  String get ticketMessageHint => 'Type your message...';

  @override
  String ticketStatusLine(Object status) {
    return 'Status: $status';
  }

  @override
  String get ticketPdfFile => 'PDF file';

  @override
  String get ticketImageAttached => 'Attached image';

  @override
  String get ticketRateSupport => 'Rate your support experience';

  @override
  String get ticketCloseWithRating => 'Close ticket with rating';

  @override
  String get ticketNoteOptional => 'Add your note (optional)';

  @override
  String get ticketSaveRating => 'Save rating';

  @override
  String get ticketClose => 'Close ticket';

  @override
  String get ticketsLoadFailed => 'Could not load tickets.';

  @override
  String get ticketFetchFailed => 'Could not fetch the ticket data.';

  @override
  String get ticketCloseFailed => 'Could not close the ticket right now.';

  @override
  String get ticketRefreshFailed => 'Could not refresh the conversation.';

  @override
  String get termsUseTitle => 'Using the app';

  @override
  String get termsUseBody1 =>
      'The app is used to browse products, create an account, manage orders, contact support, and receive order-related updates.';

  @override
  String get termsUseBody2 =>
      'The app must be used lawfully and without attempting to disrupt or abuse the service.';

  @override
  String get termsAccountsTitle => 'Accounts';

  @override
  String get termsAccountsBody1 =>
      'Users are responsible for the accuracy of the data they provide, such as name, phone number and address, and for keeping their sign-in details confidential.';

  @override
  String get termsOrdersTitle => 'Orders, prices and offers';

  @override
  String get termsOrdersBody1 =>
      'Prices and offers are shown according to the data available from the store. Some offers may be limited by time or quantity, and appear only while active.';

  @override
  String get termsOrdersBody2 =>
      'Product availability or price may change before the final order confirmation, depending on store stock and policies.';

  @override
  String get termsPaymentTitle => 'Payment and delivery';

  @override
  String get termsPaymentBody1 =>
      'Payment and delivery depend on the methods available in the app and in the service areas. The store may request proof of payment when a payment method requires it.';

  @override
  String get termsPaymentBody2 =>
      'A valid address and phone number must be entered to facilitate contact and delivery.';

  @override
  String get termsCancelTitle => 'Cancellation and returns';

  @override
  String get termsCancelBody =>
      'Cancellation or return requests are subject to the store policy, the order status and the nature of the product. You can contact support to inquire about ongoing orders.';

  @override
  String get termsLiabilityTitle => 'Limitation of liability';

  @override
  String get termsLiabilityBody =>
      'We strive to keep data accurate and the service stable, but technical errors or availability changes may occur. The app is not responsible for any improper use or incorrect data entered by the user.';

  @override
  String get termsContactTitle => 'Contact';

  @override
  String get termsContactBody =>
      'You can contact support from inside the app for any question about orders, your account, payment, delivery, or these terms.';

  @override
  String get termsFooter =>
      'By using the app, you agree to these simplified terms for an online store.';

  @override
  String get privacyCollectTitle => 'Data we collect';

  @override
  String get privacyCollectBody1 =>
      'We may collect your name, phone number, address, city, order data, cart, favorites, payment data or proof of payment when needed, device notification token, and technical data and error logs that help us improve stability.';

  @override
  String get privacyCollectBody2 =>
      'We only request the location when the user taps the option to use my location to fill in the address.';

  @override
  String get privacyWhyTitle => 'Why we collect data';

  @override
  String get privacyWhyBody =>
      'We use data to create the account, complete orders, prepare delivery, provide support, send order-related notifications, improve performance, prevent errors, and protect the account.';

  @override
  String get privacyShareTitle => 'Data sharing';

  @override
  String get privacyShareBody =>
      'We may share only the necessary data with service providers such as payment, delivery, notifications, analytics or error monitoring services, to the extent required to operate the order and the service.';

  @override
  String get privacyStorageTitle => 'Storage and protection';

  @override
  String get privacyStorageBody =>
      'We handle the session using secure tokens and never show the password inside the app. We use the storage mechanisms available on the system to protect session and sensitive data.';

  @override
  String get privacyRetentionTitle => 'Retention and deletion';

  @override
  String get privacyRetentionBody =>
      'We keep data for as long as needed to operate the account, orders, support and legal obligations. When the account is deleted, the data linked to it is deleted or requested to be deleted according to legal requirements and ongoing orders.';

  @override
  String get privacyRightsTitle => 'User rights';

  @override
  String get privacyRightsBody =>
      'Users can request to update their data, inquire about how it is used, or request account deletion from inside the app when supported by the server.';

  @override
  String get privacyContactTitle => 'Contacting the store';

  @override
  String get privacyContactBody =>
      'For any question about privacy or data, you can contact support from inside the app or through the store official channels.';

  @override
  String get privacyFooter =>
      'Here we briefly and clearly explain how Lexi Mega Store handles your data inside the app.';

  @override
  String get invoiceTitle => 'Invoice';

  @override
  String get invoiceSharePdf => 'Share PDF';

  @override
  String get invoiceDownloadPdf => 'Download PDF';

  @override
  String invoiceOrderTitle(Object number) {
    return 'Order invoice #$number';
  }

  @override
  String get invoicePaymentMethod => 'Payment method';

  @override
  String get invoiceBuyerData => 'Buyer details';

  @override
  String get invoiceCourierData => 'Courier details';

  @override
  String get invoiceCourierName => 'Courier name';

  @override
  String get invoiceCourierPhone => 'Courier phone';

  @override
  String get invoiceItems => 'Invoice items';

  @override
  String invoiceItemsCount(Object count) {
    return '$count products';
  }

  @override
  String get invoiceNoItems => 'No items available for this invoice.';

  @override
  String invoiceQtyUnitPrice(Object qty, Object price) {
    return 'Quantity: $qty  •  Unit price: $price';
  }

  @override
  String get invoiceDiscount => 'Discount';

  @override
  String get invoiceTax => 'Tax';

  @override
  String get invoiceFinalTotal => 'Final total';

  @override
  String get invoiceVerifyTitle => 'Verify the invoice';

  @override
  String get invoiceVerifyScan =>
      'You can scan the QR code to verify the invoice electronically.';

  @override
  String get invoiceQrNote =>
      'This QR code is for verifying the invoice.\nYou can open the verification page directly from the button below.';

  @override
  String get invoiceOpenVerify => 'Open verification page';

  @override
  String get invoiceVerifyUnavailable =>
      'The verification link is not available for this invoice right now.';

  @override
  String get invoiceSignatureNote =>
      'This invoice is from Lexi Mega Store and does not need a signature because it is electronically signed.';

  @override
  String get invoiceCannotDisplay =>
      'Could not display the invoice inside the app.';

  @override
  String get invoiceOpenInBrowserHint =>
      'You can open the invoice in the browser.';

  @override
  String get invoiceOpenInBrowser => 'Open in browser';

  @override
  String invoiceDownloadFailed(Object error) {
    return 'Could not download the invoice: $error';
  }

  @override
  String invoiceShareFailed(Object error) {
    return 'Could not share the invoice: $error';
  }

  @override
  String get invoiceInvalidLink => 'Invalid link.';

  @override
  String get invoiceOpenLinkFailed => 'Could not open the link.';

  @override
  String get lockPinSaveFailed => 'Could not save the PIN. Please try again.';

  @override
  String get lockBiometricEnableFailed => 'Could not enable fingerprint.';

  @override
  String get lockConfirmPin => 'Confirm PIN';

  @override
  String get lockCreatePin => 'Create PIN';

  @override
  String get lockReenterPin => 'Re-enter the same code to confirm.';

  @override
  String get lockEnter4Digits => 'Enter a 4-digit code to protect the app.';

  @override
  String get lockPinMismatch => 'The codes do not match. Try again.';

  @override
  String get lockRestartEntry => 'Start over';

  @override
  String get lockSkipNow => 'Skip for now';

  @override
  String get lockEnableBiometric => 'Enable fingerprint';

  @override
  String get lockBiometricQuestion =>
      'Do you want to unlock the app with your fingerprint instead of entering your PIN every time?';

  @override
  String get commonLaterAlt => 'Later';

  @override
  String get orderStatusDeliveredUnpaid => 'Delivered - unpaid';

  @override
  String checkoutUnknownAction(String orderId) {
    return 'We received order $orderId, but this app version cannot complete the next payment step. Check My Orders or update the app.';
  }

  @override
  String get checkoutPreviousUnresolved =>
      'Your previous attempt got no reply. Check My Orders first, then press again if you want to send a new order.';

  @override
  String get categoryProducts => 'Category products';

  @override
  String get brandProducts => 'Brand products';

  @override
  String products(Object brandName) {
    return '$brandName products';
  }

  @override
  String get shamCash => 'Sham Cash';

  @override
  String get typeTheOrderNumberHere => 'Type the order number here...';

  @override
  String get anUnexpectedErrorOccurredPleaseTry =>
      'An unexpected error occurred. Please try again.';

  @override
  String get unauthorizedAccess => 'Unauthorized access';

  @override
  String get noInternetConnection => 'No internet connection';

  @override
  String get theConnectionTimedOut => 'The connection timed out';

  @override
  String get unknownError => 'Unknown error';

  @override
  String get invalidSecurityCertificate => 'Invalid security certificate';

  @override
  String get theRequestWasCancelled => 'The request was cancelled';

  @override
  String get aServerErrorOccurredPleaseTry =>
      'A server error occurred. Please try again later.';

  @override
  String get theServerJwtSetupIsIncorrect =>
      'The server JWT setup is incorrect. Check wp-config.php and that the Authorization header is passed through.';

  @override
  String get theConnectionWasRefusedByThe =>
      'The connection was refused by the protection provider. Try another network or turn off Private DNS.';

  @override
  String get youDoNotHavePermissionTo =>
      'You do not have permission to access this';

  @override
  String get resourceNotFound => 'Resource not found';

  @override
  String get tooManyRequestsPleaseTryAgain =>
      'Too many requests, please try again later';

  @override
  String get confirmYourIdentityToOpenThe =>
      'Confirm your identity to open the app';

  @override
  String get accountDeletionIsCurrentlyUnavailableOn =>
      'Account deletion is currently unavailable on the server. Please contact support.';

  @override
  String get currentLocation => 'Current location';

  @override
  String get pleaseTurnOnLocationServicesOn =>
      'Please turn on location services on your device.';

  @override
  String get locationPermissionIsPermanentlyDeniedOpen =>
      'Location permission is permanently denied. Open Settings.';

  @override
  String get locationPermissionWasDenied => 'Location permission was denied.';

  @override
  String get timedOutWhileGettingYourGps =>
      'Timed out while getting your GPS location.';

  @override
  String get couldNotReadYourCurrentLocation =>
      'Could not read your current location right now.';

  @override
  String currentLocation2(Object lat, Object lng) {
    return 'Current location ($lat, $lng)';
  }

  @override
  String get youMustSignInToDelete =>
      'You must sign in to delete your account.';

  @override
  String get notAvailable => 'Not available';

  @override
  String get signInFailedNoTokenWas => 'Sign in failed: no token was received.';

  @override
  String get couldNotUploadTheImageRight =>
      'Could not upload the image right now.';

  @override
  String get couldNotCompleteTheRequest => 'Could not complete the request.';

  @override
  String get theBrowserCouldNotReachThe =>
      'The browser could not reach the server. Check the CORS settings.';

  @override
  String get shopByBrand => 'Shop by brand';

  @override
  String get couldNotReadTheCouponData =>
      'Could not read the coupon data from the server.';

  @override
  String get couldNotApplyTheCouponRight =>
      'Could not apply the coupon right now.';

  @override
  String get couponAppliedSuccessfully => 'Coupon applied successfully.';

  @override
  String get invalidCouponCode => 'Invalid coupon code.';

  @override
  String get shopByCategory => 'Shop by category';

  @override
  String get yourCartIsEmpty => 'Your cart is empty.';

  @override
  String get theOrderWasNotCreated => 'The order was not created.';

  @override
  String get couldNotCompleteTheOrderPlease =>
      'Could not complete the order. Please try again.';

  @override
  String get aServerErrorOccurredPleaseTry2 =>
      'A server error occurred. Please try again.';

  @override
  String get theInformationEnteredIsInvalidOr =>
      'The information entered is invalid or incomplete.';

  @override
  String get pleaseSignInAgain => 'Please sign in again.';

  @override
  String get cartUnavailableTitle => 'Some items are no longer available';

  @override
  String get cartUnavailableBody =>
      'Remove them to continue. The rest of your cart stays as it is.';

  @override
  String get cartUnavailableRemove => 'Remove';

  @override
  String get details => 'Details';

  @override
  String get allProducts => 'All products';

  @override
  String get sale => 'Sale';

  @override
  String get bestSellers => 'Best sellers';

  @override
  String get onlineExclusive => 'Online exclusive';

  @override
  String get weeklyDeals => 'Weekly deals';

  @override
  String get clearance => 'Clearance';

  @override
  String get refurbished => 'Refurbished';

  @override
  String get discoverOurTopPicks => 'Discover our top picks';

  @override
  String get noProductsInThisTabRight => 'No products in this tab right now';

  @override
  String get reject => 'Reject';

  @override
  String get accept => 'Accept';

  @override
  String get theInvoiceLinkIsNotAvailable =>
      'The invoice link is not available.';

  @override
  String get failed => 'Failed';

  @override
  String get invalidOrderId => 'Invalid order ID.';

  @override
  String get unsupportedInvoiceFormat => 'Unsupported invoice format';

  @override
  String invoice(Object value) {
    return 'Invoice $value';
  }

  @override
  String invoice2(Object value) {
    return 'Invoice #$value';
  }

  @override
  String status(Object value) {
    return 'Status: $value';
  }

  @override
  String date(Object createdAt) {
    return 'Date: $createdAt';
  }

  @override
  String total(Object value) {
    return 'Total: $value';
  }

  @override
  String get verifyInvoice => 'Verify invoice';

  @override
  String get scanTheQrCodeToVerify => 'Scan the QR code to verify';

  @override
  String get finalInvoice => 'Final invoice';

  @override
  String get proformaInvoice => 'Proforma invoice';

  @override
  String get cashOnDelivery => 'Cash on delivery';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get carton => 'Carton';

  @override
  String pieces(Object value) {
    return ' ($value pieces)';
  }

  @override
  String get piece => 'Piece';

  @override
  String get incompleteShamCashOrders => 'Incomplete Sham Cash orders';

  @override
  String orderNumber(Object value) {
    return 'Order number: #$value';
  }

  @override
  String amount(Object amountDisplay) {
    return 'Amount: $amountDisplay';
  }

  @override
  String get noIncompleteShamCashOrders => 'No incomplete Sham Cash orders';

  @override
  String get allYourShamCashOrdersHave =>
      'All your Sham Cash orders have a receipt attached.';

  @override
  String get pdfExportIsAvailableOnlyFor =>
      'PDF export is available only for completed or processing orders.';

  @override
  String get invoiceDetails => 'Invoice details';

  @override
  String get orderNumber2 => 'Order number';

  @override
  String get status2 => 'Status';

  @override
  String get thereAreNoProductsInThis =>
      'There are no products in this invoice.';

  @override
  String get orderedProducts => 'Ordered products';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get quantity => 'Quantity';

  @override
  String get totals => 'Totals';

  @override
  String get finalTotal => 'Final total:';

  @override
  String get thisInvoiceIsIssuedByLexi =>
      'This invoice is issued by Lexi Mega Store and needs no signature because it is electronically signed';

  @override
  String get couldNotSubmitTheReviewRight =>
      'Could not submit the review right now. Please try again later.';

  @override
  String get option => 'Option';

  @override
  String get toConfirmTypeTheWordAnd =>
      'To confirm, type the word \"Delete\" and then press Delete account. Nothing is reported as successful unless the server confirms it.';

  @override
  String get type => 'Type Delete';

  @override
  String welcome(Object value) {
    return 'Welcome $value';
  }

  @override
  String get signInToSaveYourDetails =>
      'Sign in to save your details and use them at checkout.';

  @override
  String get youCanManageYourOrdersAnd =>
      'You can manage your orders and details from this page.';

  @override
  String get youDoNotHavePermissionTo2 =>
      'You do not have permission to add a quick offer. Please sign in as a manager.';

  @override
  String get couldNotReachTheServerCheck =>
      'Could not reach the server. Check your internet connection and try again.';

  @override
  String get theServerConnectionTimedOutCheck =>
      'The server connection timed out. Check your internet connection and try again.';

  @override
  String get couldNotSaveTheQuickOffer =>
      'Could not save the quick offer. Please try again.';

  @override
  String get theSelectedProductDoesNotExist =>
      'The selected product does not exist in the store.';

  @override
  String get invalidPriceTheOfferPriceMust =>
      'Invalid price. The offer price must be lower than the original price and greater than zero.';

  @override
  String get invalidDatesTheStartDateMust =>
      'Invalid dates. The start date must be before the end date.';

  @override
  String get couldNotCreateTheQuickOffer =>
      'Could not create the quick offer because of a server error. Please try again.';

  @override
  String get thereIsAConflictingOrDuplicate =>
      'There is a conflicting or duplicate offer for this product.';

  @override
  String get quickOfferNotFound => 'Quick offer not found.';

  @override
  String get aCancelledOfferCannotBeActivated =>
      'A cancelled offer cannot be activated.';

  @override
  String get anExpiredOfferCannotBeActivated =>
      'An expired offer cannot be activated.';

  @override
  String get noChangesWereMadeToThe => 'No changes were made to the offer.';

  @override
  String get couldNotUpdateTheQuickOffer =>
      'Could not update the quick offer. Please try again.';

  @override
  String get couldNotDeleteTheQuickOffer =>
      'Could not delete the quick offer. Please try again.';

  @override
  String get unexpectedResponseFromTheServerPlease =>
      'Unexpected response from the server. Please try again.';

  @override
  String get theOfferDataIsIncorrectCheck =>
      'The offer data is incorrect. Check the price, date and product.';

  @override
  String get theQuickOffersRouteIsNot =>
      'The quick offers route is not available on the server.';

  @override
  String get aServerErrorOccurredWhileSaving =>
      'A server error occurred while saving the offer. Please check the server logs.';

  @override
  String get theSelectedProductIsInvalidChoose =>
      'The selected product is invalid. Choose a valid product.';

  @override
  String get theProductNameCannotBeEmpty => 'The product name cannot be empty.';

  @override
  String get theOriginalPriceMustBeGreater =>
      'The original price must be greater than zero.';

  @override
  String get theOfferPriceMustBeGreater =>
      'The offer price must be greater than zero.';

  @override
  String get theOfferPriceMustBeLower =>
      'The offer price must be lower than the original price.';

  @override
  String get theDiscountTypeMustBeFixed =>
      'The discount type must be \"fixed\" or \"percentage\".';

  @override
  String get theStartDateMustBeBefore =>
      'The start date must be before the end date.';

  @override
  String get invalidStockRange => 'Invalid stock range.';

  @override
  String get h => 'h';

  @override
  String get m => 'm';

  @override
  String get freeShipping => 'Free shipping';

  @override
  String addToGetFreeShipping(Object amount) {
    return 'Add $amount to get free shipping.';
  }

  @override
  String get greatYourOrderNowQualifiesFor =>
      'Great! Your order now qualifies for free shipping.';

  @override
  String get couldNotLoadTheSupportInbox => 'Could not load the support inbox.';

  @override
  String get couldNotLoadTheTicketDetails =>
      'Could not load the ticket details.';

  @override
  String get couldNotSendTheReply => 'Could not send the reply.';

  @override
  String get couldNotSaveTheNote => 'Could not save the note.';

  @override
  String get couldNotAssignTheStaffMember =>
      'Could not assign the staff member.';

  @override
  String get couldNotUpdateTheTicket => 'Could not update the ticket.';

  @override
  String get couldNotLoadTheSavedReplies => 'Could not load the saved replies.';

  @override
  String get couldNotSaveTheSavedReplies => 'Could not save the saved replies.';

  @override
  String get couldNotLoadTheSupportStatistics =>
      'Could not load the support statistics.';

  @override
  String get normal => 'Normal';

  @override
  String get general => 'General';

  @override
  String get awaitingSupport => 'Awaiting support';

  @override
  String get closed => 'Closed';

  @override
  String get open => 'Open';

  @override
  String product(Object productId) {
    return 'Product #$productId';
  }

  @override
  String get couldNotLoadTheImage => 'Could not load the image';

  @override
  String get commonDeleteWord => 'Delete';

  @override
  String get guestCustomerName => 'valued customer';

  @override
  String get invoiceProduct => 'Product';

  @override
  String get variationTypeLabel => 'Type';

  @override
  String get colorWord => 'Color';

  @override
  String get receiptVerified => 'Receipt verified';

  @override
  String get serverJwtSetupErrorCheckJwt =>
      'Server JWT setup error. Check JWT_AUTH_SECRET_KEY and that the Authorization header is passed through.';

  @override
  String get thisAccountIsNotAllowedTo =>
      'This account is not allowed to access the control panel.';

  @override
  String flashOffer(Object productName) {
    return 'Flash offer: $productName';
  }

  @override
  String get workingOnIt => 'Working on it';

  @override
  String get creatingAFlashOfferDraft => 'Creating a flash offer draft...';

  @override
  String get done => 'Done';

  @override
  String get theOfferDraftWasCreatedAnd =>
      'The offer draft was created and awaits approval.';

  @override
  String get couldNotComplete => 'Could not complete';

  @override
  String get couldNotCreateTheOfferDraft =>
      'Could not create the offer draft right now.';

  @override
  String get pinningTheProductToTheHome =>
      'Pinning the product to the home page...';

  @override
  String get theProductWasPinnedToThe =>
      'The product was pinned to the home page.';

  @override
  String get couldNotPinTheProductRight =>
      'Could not pin the product right now.';

  @override
  String get chooseTheSectionToPinTo => 'Choose the section to pin to';

  @override
  String get flashOffers => 'Flash offers';

  @override
  String get trendingProducts => 'Trending products';

  @override
  String get bestSellers2 => 'Best sellers';

  @override
  String get overview => 'Overview';

  @override
  String get opportunities => 'Opportunities';

  @override
  String get wishlist => 'Wishlist';

  @override
  String get search => 'Search';

  @override
  String get suggestedBundles => 'Suggested bundles';

  @override
  String get stockAlerts => 'Stock alerts';

  @override
  String get today => 'Today';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get couldNotLoadThePerformanceIndicators =>
      'Could not load the performance indicators.';

  @override
  String get sessions => 'Sessions';

  @override
  String get productViews => 'Product views';

  @override
  String get addToCart2 => 'Add to cart';

  @override
  String get checkoutStarted => 'Checkout started';

  @override
  String get purchases => 'Purchases';

  @override
  String get revenue => 'Revenue';

  @override
  String get last24Hours => 'Last 24 hours';

  @override
  String get couldNotLoadTrendingProducts =>
      'Could not load trending products.';

  @override
  String get noTrendingDataInTheSelected =>
      'No trending data in the selected period.';

  @override
  String viewsCartPurchases(Object value, Object value2, Object value3) {
    return 'Views: $value  •  Cart: $value2  •  Purchases: $value3';
  }

  @override
  String score(Object value, Object value2) {
    return 'Score $value • $value2';
  }

  @override
  String get couldNotLoadTheOpportunities =>
      'Could not load the opportunities.';

  @override
  String get noCriticalOpportunitiesRightNow =>
      'No critical opportunities right now.';

  @override
  String viewsCartPurchases2(Object value, Object value2, Object value3) {
    return 'Views $value • Cart $value2 • Purchases $value3';
  }

  @override
  String conversion(Object conversionPercent, Object value) {
    return 'Conversion $conversionPercent% • $value';
  }

  @override
  String get createFlashOffer => 'Create flash offer';

  @override
  String get pinToHomePage => 'Pin to home page';

  @override
  String get couldNotLoadWishlistData => 'Could not load wishlist data.';

  @override
  String get noWishlistDataYet => 'No wishlist data yet.';

  @override
  String addedToWishlists(Object value) {
    return 'Added to wishlists: $value';
  }

  @override
  String get couldNotLoadSearchAnalytics => 'Could not load search analytics.';

  @override
  String get topSearches => 'Top searches';

  @override
  String get noSearchDataYet => 'No search data yet.';

  @override
  String times(Object value) {
    return '$value times';
  }

  @override
  String get searchesWithNoResults => 'Searches with no results';

  @override
  String get noSearchesWithoutResults => 'No searches without results.';

  @override
  String withoutResultsSearches(Object value, Object value2) {
    return '$value without results • $value2 searches';
  }

  @override
  String get chooseAProductToAnalyzeBundles =>
      'Choose a product to analyze bundles';

  @override
  String get couldNotLoadTheSuggestedProducts =>
      'Could not load the suggested products.';

  @override
  String get noProductsAvailableForBundleAnalysis =>
      'No products available for bundle analysis.';

  @override
  String get couldNotLoadTheSuggestedBundles =>
      'Could not load the suggested bundles.';

  @override
  String get chooseAProductFirstToSee =>
      'Choose a product first to see what is bought with it.';

  @override
  String get noSuggestedBundlesForThisProduct =>
      'No suggested bundles for this product in the current period.';

  @override
  String mainProduct(Object value) {
    return 'Main product: $value';
  }

  @override
  String boughtTogetherTimes(Object value) {
    return 'Bought together $value times';
  }

  @override
  String get couldNotLoadStockAlerts => 'Could not load stock alerts.';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get noProductsAreOutOfStock => 'No products are out of stock.';

  @override
  String stock(Object value) {
    return 'Stock: $value';
  }

  @override
  String get lowStock => 'Low stock';

  @override
  String get noProductsAreLowOnStock => 'No products are low on stock.';

  @override
  String availableMinimum(Object value, Object value2) {
    return 'Available $value • Minimum $value2';
  }

  @override
  String get highDemandLowStock => 'High demand + low stock';

  @override
  String get noHighDemandLowStockCases =>
      'No high-demand, low-stock cases right now.';

  @override
  String msg7dayviewsavailable(Object value, Object value2) {
    return '7-day views: $value • Available: $value2';
  }

  @override
  String get conversionTodayVsTheLast7 =>
      'Conversion: today vs the last 7 days';

  @override
  String today7Days(Object value, Object value2) {
    return 'Today $value% • 7 days $value2%';
  }

  @override
  String get conversionRate => 'Conversion rate';

  @override
  String get addToCartRate => 'Add-to-cart rate';

  @override
  String get checkoutStartRate => 'Checkout start rate';

  @override
  String get averageOrderValue => 'Average order value';

  @override
  String get addBanner => 'Add banner';

  @override
  String get retry => 'Retry';

  @override
  String get addTheFirstBanner => 'Add the first banner';

  @override
  String get thereIsNoHeroBannerSection =>
      'There is no hero_banner section, so moving products will not appear on the home page.';

  @override
  String get theHeroBannerSectionIsOff =>
      'The hero_banner section is off. Turn it on in Sections to show the moving products.';

  @override
  String get theHeroBannerSectionIsOn =>
      'The hero_banner section is on but has no products. Add them with the \"Moving products\" button.';

  @override
  String movingProductsOnTheHomePage(Object heroItemsCount) {
    return 'Moving products on the home page come only from hero_banner ($heroItemsCount products).';
  }

  @override
  String get noBannersAreActiveSoThe =>
      'No banners are active, so the preview shows all of them (including inactive ones).';

  @override
  String get livePreview => 'Live preview';

  @override
  String get nothingToPreview => 'Nothing to preview';

  @override
  String banner(Object value) {
    return 'Banner $value';
  }

  @override
  String get noLink => 'No link';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get deleteBanner => 'Delete banner';

  @override
  String get deleteThisBanner => 'Delete this banner?';

  @override
  String get bannerEditor => 'Banner editor';

  @override
  String get imageUrl => 'Image URL *';

  @override
  String get linkOnTapOptional => 'Link on tap (optional)';

  @override
  String get titleOptional => 'Title (optional)';

  @override
  String get shortDescriptionOptional => 'Short description (optional)';

  @override
  String get badge => 'Badge';

  @override
  String get ctaText => 'CTA text';

  @override
  String get textColor => 'Text color';

  @override
  String get badgeColor => 'Badge color';

  @override
  String get theImageUrlIsRequired => 'The image URL is required.';

  @override
  String get save => 'Save';

  @override
  String get savingBanners => 'Saving banners...';

  @override
  String get bannersSaved => 'Banners saved.';

  @override
  String get couldNotSaveTheBannersRight =>
      'Could not save the banners right now.';

  @override
  String get confirmSchedule => 'Confirm schedule';

  @override
  String get chooseProduct => 'Choose product';

  @override
  String get setPrice => 'Set price';

  @override
  String syp(Object value) {
    return 'SYP $value';
  }

  @override
  String get schedule => 'Schedule';

  @override
  String get chooseACategory => 'Choose a category';

  @override
  String get chooseAProduct => 'Choose a product:';

  @override
  String error(Object e) {
    return 'Error: $e';
  }

  @override
  String get pleaseChooseAProductFirst => 'Please choose a product first';

  @override
  String currentPrice(Object value) {
    return 'Current price: $value';
  }

  @override
  String get offerPriceSyp => 'Offer price (SYP)';

  @override
  String get startTime => 'Start time';

  @override
  String get endTime => 'End time';

  @override
  String get pleaseChooseAProduct => 'Please choose a product';

  @override
  String get sorryThisProductIsCurrentlyOut =>
      'Sorry, this product is currently out of stock';

  @override
  String get pleaseSetTheOfferPrice => 'Please set the offer price';

  @override
  String get enterAValidPriceGreaterThan =>
      'Enter a valid price greater than zero';

  @override
  String theOfferPriceMustBeLower2(Object value) {
    return 'The offer price must be lower than the original price ($value)';
  }

  @override
  String get theEndDateMustBeIn => 'The end date must be in the future';

  @override
  String get theStartDateMustBeBefore2 =>
      'The start date must be before the end date';

  @override
  String get attention => 'Attention';

  @override
  String get theOfferStartTimeIsNow =>
      'The offer start time is now in the past. Start the offer now?';

  @override
  String get changeTime => 'Change time';

  @override
  String get startNow => 'Start now';

  @override
  String get theEndDateMustBeAfter =>
      'The end date must be after the new start date';

  @override
  String get creatingTheOfferOnTheServer =>
      'Creating the offer on the server...';

  @override
  String get offerCreated => 'Offer created.';

  @override
  String get thereAreNoProductsInThis2 =>
      'There are no products in this category';

  @override
  String couldNotLoadProducts(Object e) {
    return 'Could not load products: $e';
  }

  @override
  String somethingWentWrong(Object err) {
    return 'Something went wrong: $err';
  }

  @override
  String get ended => 'Ended';

  @override
  String get scheduled => 'Scheduled';

  @override
  String get liveNow => 'Live now';

  @override
  String get activate => 'Activate';

  @override
  String get starts => 'Starts';

  @override
  String get ends => 'Ends';

  @override
  String get offerEnded => 'Offer ended';

  @override
  String get offerCancelled => 'Offer cancelled';

  @override
  String get startsIn => 'Starts in:';

  @override
  String get liveNowEndsIn => 'Live now! Ends in:';

  @override
  String get cancelOffer => 'Cancel offer?';

  @override
  String cancelTheOfferOn(Object value) {
    return 'Cancel the offer on \"$value\"?';
  }

  @override
  String get yesCancel => 'Yes, cancel';

  @override
  String get activateOffer => 'Activate offer?';

  @override
  String activateTheOfferOnAgain(Object value) {
    return 'Activate the offer on \"$value\" again?';
  }

  @override
  String get yesActivate => 'Yes, activate';

  @override
  String get thereAreNoOffersYet => 'There are no offers yet';

  @override
  String get addNewOffer => 'Add new offer';

  @override
  String sectionItems(Object value) {
    return 'Section items: $value';
  }

  @override
  String get couldNotLoadTheSectionItems => 'Could not load the section items.';

  @override
  String get searchForAProductToAdd => 'Search for a product to add...';

  @override
  String get search2 => 'Search';

  @override
  String get thereAreNoItemsInThis => 'There are no items in this section.';

  @override
  String get couldNotSearchRightNow => 'Could not search right now.';

  @override
  String get savingSectionItems => 'Saving section items...';

  @override
  String get sectionItemsSaved => 'Section items saved.';

  @override
  String couldNotSaveTheSectionItems(Object e) {
    return 'Could not save the section items.\n$e';
  }

  @override
  String get couldNotLoadTheSections => 'Could not load the sections.';

  @override
  String get thereAreNoSectionsYet => 'There are no sections yet.';

  @override
  String items(Object value, Object value2) {
    return '$value • Items: $value2';
  }

  @override
  String get manageItems => 'Manage items';

  @override
  String get savingSectionOrder => 'Saving section order...';

  @override
  String get sectionOrderSaved => 'Section order saved.';

  @override
  String get couldNotSaveTheSectionOrder => 'Could not save the section order.';

  @override
  String get deleteSection => 'Delete section';

  @override
  String get permanentlyDeleteThisSection => 'Permanently delete this section?';

  @override
  String get deleting => 'Deleting...';

  @override
  String get sectionDeleted => 'Section deleted.';

  @override
  String get couldNotDeleteTheSection => 'Could not delete the section.';

  @override
  String get mainBanner => 'Main banner';

  @override
  String get manual => 'Manual';

  @override
  String get category => 'Category';

  @override
  String get offers => 'Offers';

  @override
  String get quickDeals => 'Quick deals';

  @override
  String get productPicks => 'Product picks';

  @override
  String get horizontalProductSlider => 'Horizontal product slider';

  @override
  String get navigationCircles => 'Navigation circles';

  @override
  String get bannerSlider => 'Banner slider';

  @override
  String get compactGrid => 'Compact grid';

  @override
  String get invalidBackgroundColorUseAHex =>
      'Invalid background color. Use a hex value (e.g. #FFFFFF or FFFFFF)';

  @override
  String get invalidAccentColorUseAHex =>
      'Invalid accent color. Use a hex value (e.g. #FFFFFF or FFFFFF)';

  @override
  String get couldNotLoadTheCategories => 'Could not load the categories.';

  @override
  String get noCategoriesAvailable => 'No categories available.';

  @override
  String products2(Object value) {
    return 'Products: $value';
  }

  @override
  String get saving => 'Saving...';

  @override
  String get saveOrder => 'Save order';

  @override
  String get saveTheCurrentCategoryOrder => 'Save the current category order?';

  @override
  String get orderSaved => 'Order saved.';

  @override
  String get couldNotSaveTheOrder => 'Could not save the order.';

  @override
  String get couldNotLoadTheCategories2 => 'Could not load the categories.';

  @override
  String get couldNotLoadTheCategoryProducts =>
      'Could not load the category products.';

  @override
  String get searchForAProductInThe =>
      'Search for a product in the category...';

  @override
  String get pinned => 'Pinned';

  @override
  String get otherProducts => 'Other products';

  @override
  String get resetOrder => 'Reset order';

  @override
  String get noPinnedProducts => 'No pinned products.';

  @override
  String get noUnpinnedProducts => 'No unpinned products.';

  @override
  String get savingOrder => 'Saving order...';

  @override
  String get productOrderSaved => 'Product order saved.';

  @override
  String get allManualOrderingForThisCategory =>
      'All manual ordering for this category will be removed. Continue?';

  @override
  String get resetting => 'Resetting...';

  @override
  String get orderReset => 'Order reset.';

  @override
  String get couldNotResetTheOrder => 'Could not reset the order.';

  @override
  String syp2(Object value, Object value2) {
    return 'SYP $value • $value2';
  }

  @override
  String get approved => 'Approved';

  @override
  String get trash => 'Trash';

  @override
  String onProduct(Object value) {
    return 'On product: $value';
  }

  @override
  String get approve => 'Approve';

  @override
  String get unapprove => 'Unapprove';

  @override
  String get noReviews => 'No reviews';

  @override
  String get noReviewsAwaitingModeration => 'No reviews awaiting moderation';

  @override
  String get noApprovedReviews => 'No approved reviews';

  @override
  String get theTrashIsEmpty => 'The trash is empty';

  @override
  String get couldNotLoadTheNotificationSettings =>
      'Could not load the notification settings.';

  @override
  String get couldNotLoadTheFirebaseSettings =>
      'Could not load the Firebase settings.';

  @override
  String get couldNotSaveTheFirebaseSettings =>
      'Could not save the Firebase settings.';

  @override
  String get couldNotSendTheNotification => 'Could not send the notification.';

  @override
  String get couldNotLoadTheCampaignLog => 'Could not load the campaign log.';

  @override
  String get theOrderCannotBeApprovedBefore =>
      'The order cannot be approved before the payment receipt is uploaded.';

  @override
  String get youAreNotAllowedToPerform =>
      'You are not allowed to perform this action.';

  @override
  String get couldNotCompleteTheActionCheck =>
      'Could not complete the action. Check the details and try again.';

  @override
  String get theServiceIsCurrentlyUnavailableTry =>
      'The service is currently unavailable. Try again later.';

  @override
  String get noCouponsAdded => 'No coupons added.';

  @override
  String used(Object value, Object value2) {
    return 'Used: $value / $value2';
  }

  @override
  String expires(Object value) {
    return 'Expires: $value';
  }

  @override
  String off(Object value) {
    return '$value% off';
  }

  @override
  String fixedDiscount(Object value) {
    return 'Fixed discount $value';
  }

  @override
  String productDiscount(Object value) {
    return 'Product discount $value';
  }

  @override
  String get deleteCoupon => 'Delete coupon';

  @override
  String deleteTheCoupon(Object value) {
    return 'Delete the coupon \"$value\"?';
  }

  @override
  String get editCoupon => 'Edit coupon';

  @override
  String get addCoupon => 'Add coupon';

  @override
  String get couponCode => 'Coupon code';

  @override
  String get msgRequired => 'Required';

  @override
  String get discountType => 'Discount type';

  @override
  String get percentage => 'Percentage';

  @override
  String get fixedCartDiscount => 'Fixed cart discount';

  @override
  String get fixedProductDiscount => 'Fixed product discount';

  @override
  String get discountValue => 'Discount value';

  @override
  String get minimumOrderAmount => 'Minimum order amount';

  @override
  String get usageLimit => 'Usage limit';

  @override
  String get leaveEmptyForUnlimited => 'Leave empty for unlimited';

  @override
  String get expiryDate => 'Expiry date';

  @override
  String get none => 'None';

  @override
  String get individualUseOnly => 'Individual use only';

  @override
  String get excludeDiscountedProducts => 'Exclude discounted products';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get theAdminSessionHasEndedPlease =>
      'The admin session has ended. Please sign in again.';

  @override
  String get couldNotReachTheServerCheck2 =>
      'Could not reach the server. Check the network and try again.';

  @override
  String get couldNotLoadTheCourierReports =>
      'Could not load the courier reports.';

  @override
  String get chooseDay => 'Choose day';

  @override
  String get loadingTheCourierLocation => 'Loading the courier location...';

  @override
  String get courierLocation => 'Courier location';

  @override
  String get noLocationRecordedForThisCourier =>
      'No location recorded for this courier yet.';

  @override
  String courierLocation2(Object value) {
    return 'Courier location: $value';
  }

  @override
  String get locationIsOutOfDate => 'Location is out of date';

  @override
  String lastUpdate(Object value) {
    return 'Last update: $value';
  }

  @override
  String minutesAgo(Object value) {
    return '$value minutes ago';
  }

  @override
  String coordinates(Object value, Object value2) {
    return 'Coordinates: $value, $value2';
  }

  @override
  String accuracyM(Object value) {
    return 'Accuracy: ±$value m';
  }

  @override
  String get startNavigation => 'Start navigation';

  @override
  String get openMap => 'Open map';

  @override
  String get refreshNow => 'Refresh now';

  @override
  String get settleCourierAccount => 'Settle courier account';

  @override
  String settleAllUncollectedCodAmountsFor(Object value, Object value2) {
    return 'Settle all uncollected (COD) amounts for courier $value?\nTotal unsettled: $value2';
  }

  @override
  String get confirmSettlement => 'Confirm settlement';

  @override
  String settled(Object total) {
    return 'Settled $total.';
  }

  @override
  String settlementFailed(Object value) {
    return 'Settlement failed: $value';
  }

  @override
  String get courierPerformanceDetails => 'Courier performance details';

  @override
  String get noCourierDataForTheCurrent =>
      'No courier data for the current filters.';

  @override
  String get reportFilters => 'Report filters';

  @override
  String day(Object dateText) {
    return 'Day: $dateText';
  }

  @override
  String get couldNotLoadTheCourierList => 'Could not load the courier list';

  @override
  String get courier => 'Courier';

  @override
  String get allCouriers => 'All couriers';

  @override
  String get couriers => 'Couriers';

  @override
  String get assignments => 'Assignments';

  @override
  String get accepted => 'Accepted';

  @override
  String get rejected => 'Rejected';

  @override
  String get delivered => 'Delivered';

  @override
  String get failedReturned => 'Failed/Returned';

  @override
  String get codCollected => 'COD collected';

  @override
  String get averageDeliveryMinutes => 'Average delivery minutes';

  @override
  String courier2(Object value) {
    return 'Courier #$value';
  }

  @override
  String get available => 'Available';

  @override
  String get unavailable => 'Unavailable';

  @override
  String active2(Object value) {
    return 'Active: $value';
  }

  @override
  String assigned(Object value) {
    return 'Assigned: $value';
  }

  @override
  String accepted2(Object value) {
    return 'Accepted: $value';
  }

  @override
  String delivered2(Object value) {
    return 'Delivered: $value';
  }

  @override
  String failedReturned2(Object value) {
    return 'Failed/Returned: $value';
  }

  @override
  String averageMin(Object value) {
    return 'Average: $value min';
  }

  @override
  String get settleAccount => 'Settle account';

  @override
  String get findCourier => 'Find courier';

  @override
  String get noDeliveriesRecordedInTheSelected =>
      'No deliveries recorded in the selected period.';

  @override
  String order(Object value) {
    return 'Order #$value';
  }

  @override
  String startDelivered(Object value, Object value2) {
    return 'Start: $value\nDelivered: $value2';
  }

  @override
  String min(Object value) {
    return '$value min';
  }

  @override
  String get adminSignIn => 'Admin sign in';

  @override
  String get enterYourEmailOrUsername => 'Enter your email or username';

  @override
  String get enterThePassword => 'Enter the password';

  @override
  String get signIn => 'Sign in';

  @override
  String get theBrowserCouldNotReachThe2 =>
      'The browser could not reach the server. There is likely a CORS/OPTIONS error on the server.';

  @override
  String get couldNotReachTheServerCheck3 =>
      'Could not reach the server. Check the network and try again.';

  @override
  String get firebaseSettings => 'Firebase settings';

  @override
  String fcmSettingsWarning(Object configWarning) {
    return 'FCM settings warning: $configWarning';
  }

  @override
  String activeProjectServiceAccount(Object value, Object value2) {
    return 'Active project: $value | Service Account: $value2';
  }

  @override
  String get enableSendingThroughFcm => 'Enable sending through FCM';

  @override
  String get whenOffNotificationsAreOnlySaved =>
      'When off, notifications are only saved inside the app';

  @override
  String get exampleLeximegastore25c4d => 'Example: leximegastore-25c4d';

  @override
  String get serverPathToTheFirebaseKey =>
      'Server path to the Firebase key file';

  @override
  String get defaultImageUrlOptional => 'Default image URL (optional)';

  @override
  String get defaultOpenMode => 'Default open mode';

  @override
  String get homePage => 'Home page';

  @override
  String get notificationsPage => 'Notifications page';

  @override
  String get insideTheApp => 'Inside the app';

  @override
  String get externalLink => 'External link';

  @override
  String get productPage => 'Product page';

  @override
  String get categoryPage => 'Category page';

  @override
  String get offersPage => 'Offers page';

  @override
  String get notificationLifetimeSeconds => 'Notification lifetime (seconds)';

  @override
  String get saving2 => 'Saving...';

  @override
  String get saveFirebaseSettings => 'Save Firebase settings';

  @override
  String get sendNotificationOffer => 'Send notification / offer';

  @override
  String get targeting => 'Targeting';

  @override
  String get allCustomers => 'All customers';

  @override
  String get allManagers => 'All managers';

  @override
  String get specificUserUserId => 'Specific user (User ID)';

  @override
  String get specificDeviceDeviceId => 'Specific device (Device ID)';

  @override
  String get audience => 'Audience';

  @override
  String get customers => 'Customers';

  @override
  String get management => 'Management';

  @override
  String get enterAValidUserId => 'Enter a valid User ID';

  @override
  String get enterTheDeviceId => 'Enter the Device ID';

  @override
  String get messageType => 'Message type';

  @override
  String get manualAlert => 'Manual alert';

  @override
  String get title => 'Title';

  @override
  String get theTitleIsRequired => 'The title is required';

  @override
  String get notificationText => 'Notification text';

  @override
  String get notificationTitleEnglish => 'Title in English (optional)';

  @override
  String get notificationTextEnglish =>
      'Notification text in English (optional)';

  @override
  String get theNotificationTextIsRequired =>
      'The notification text is required';

  @override
  String get openMethod => 'Open method';

  @override
  String get productEnterId => 'Product (enter ID)';

  @override
  String get categoryChooseOrPasteItsLink =>
      'Category (choose or paste its link)';

  @override
  String get offers2 => 'Offers';

  @override
  String get identifierId => 'Identifier (ID)';

  @override
  String get orPasteTheCategoryLinkNumber =>
      'Or paste the category link / number';

  @override
  String get internalExternalLink => 'Internal/external link';

  @override
  String get example123 => 'Example: 123';

  @override
  String get exampleHttpsLeximegaStoreSC =>
      'Example: https://leximega.store/s/c/33';

  @override
  String get exampleDealsOrHttps => 'Example: /deals or https://...';

  @override
  String get imageUrlToShowInThe =>
      'Image URL to show in the notification (optional)';

  @override
  String get sendPushThroughFirebase => 'Send push through Firebase';

  @override
  String get pleaseWait => 'Please wait...';

  @override
  String get sending => 'Sending...';

  @override
  String get sendNow => 'Send now';

  @override
  String get lastSendResult => 'Last send result';

  @override
  String savedToTheNotificationInbox(Object stored) {
    return 'Saved to the notification inbox: $stored';
  }

  @override
  String targetDevicesPush(Object targeted) {
    return 'Target devices (push): $targeted';
  }

  @override
  String sent(Object success) {
    return 'Sent: $success';
  }

  @override
  String failed2(Object failed) {
    return 'Failed: $failed';
  }

  @override
  String providerStatus(Object status) {
    return 'Provider status: $status';
  }

  @override
  String details2(Object value) {
    return 'Details: $value';
  }

  @override
  String get noCampaignsYet => 'No campaigns yet.';

  @override
  String get recentCampaigns => 'Recent campaigns';

  @override
  String time(Object date) {
    return 'Time: $date';
  }

  @override
  String targetedSentFailed(Object targeted, Object success, Object failed) {
    return 'Targeted: $targeted | Sent: $success | Failed: $failed';
  }

  @override
  String get firebaseSettingsSaved => 'Firebase settings saved';

  @override
  String get couldNotLoadTheCategoriesYou =>
      'Could not load the categories. You can paste the category link or number.';

  @override
  String get chooseACategory2 => 'Choose a category';

  @override
  String get chooseACategoryFromTheList =>
      'Choose a category from the list or paste a valid category link';

  @override
  String get forAProductEnterAValid =>
      'For a product, enter a valid ID greater than zero';

  @override
  String get forAnExternalLinkEnterA =>
      'For an external link, enter a URL starting with http:// or https://';

  @override
  String get confirmBulkSend => 'Confirm bulk send';

  @override
  String get thisNotificationWillBeSentTo =>
      'This notification will be sent to a large number of users. Continue?';

  @override
  String get yesSend => 'Yes, send';

  @override
  String get notificationSentAndCampaignRecorded =>
      'Notification sent and campaign recorded';

  @override
  String get couldNotSaveTheNotificationSettings =>
      'Could not save the notification settings right now.';

  @override
  String get notificationSettingsSaved => 'Notification settings saved.';

  @override
  String get couldNotLoadTheNotificationSettings2 =>
      'Could not load the notification settings';

  @override
  String get anUnexpectedErrorOccurredWhileLoading =>
      'An unexpected error occurred while loading the settings.';

  @override
  String get whenANewOrderArrivesIts =>
      'When a new order arrives, its full details are sent to these email addresses automatically.';

  @override
  String get managementEmails => 'Management emails';

  @override
  String get accountingEmails => 'Accounting emails';

  @override
  String get youCanEnterSeveralAddressesOne =>
      'You can enter several addresses (one per line, or separated by commas).';

  @override
  String get saveSettings => 'Save settings';

  @override
  String get sendTestEmail => 'Send test email';

  @override
  String get theTestEmailWasSentTo =>
      'The test email was sent to the addresses.';

  @override
  String recipients(Object serverMessage, Object value) {
    return '$serverMessage\nRecipients: $value';
  }

  @override
  String get couldNotSendTheTestEmail =>
      'Could not send the test email right now.';

  @override
  String get theMailProviderCheckFailedSmtp =>
      'The mail provider check failed (SMTP/OAuth). Reconnect the mail account in WP Mail SMTP settings and try again.';

  @override
  String couldNotLoadTheOrder(Object e) {
    return 'Could not load the order: $e';
  }

  @override
  String get orderSummary => 'Order summary';

  @override
  String get date2 => 'Date';

  @override
  String get numberOfProducts => 'Number of products';

  @override
  String get customerDetails => 'Customer details';

  @override
  String products3(Object value) {
    return 'Products ($value)';
  }

  @override
  String get customerNote => 'Customer note';

  @override
  String get paymentProofShamCash => 'Payment proof (Sham Cash)';

  @override
  String get noPaymentReceiptUploadedYet => 'No payment receipt uploaded yet.';

  @override
  String get sendAMessageByEmail => 'Send a message by email';

  @override
  String get sendOrderDetailsOnWhatsapp => 'Send order details on WhatsApp';

  @override
  String get deliveryLocation => 'Delivery location';

  @override
  String get area => 'Area';

  @override
  String get building => 'Building';

  @override
  String get notes => 'Notes';

  @override
  String get coordinates2 => 'Coordinates';

  @override
  String get go => 'Go';

  @override
  String get assignADeliveryCourier => 'Assign a delivery courier';

  @override
  String get couldNotLoadTheCurrentAssignment =>
      'Could not load the current assignment.';

  @override
  String get notAssigned => 'Not assigned';

  @override
  String get deliveryStatus => 'Delivery status';

  @override
  String get assignedAt => 'Assigned at';

  @override
  String get changeCourier => 'Change courier';

  @override
  String get assignToAnAvailableCourier => 'Assign to an available courier';

  @override
  String get unassignOrder => 'Unassign order';

  @override
  String get unassignThisOrderFromTheCurrent =>
      'Unassign this order from the current courier?';

  @override
  String get noCouriersAreAvailableRightNow =>
      'No couriers are available right now.';

  @override
  String activeOrders(Object value) {
    return 'Active orders: $value';
  }

  @override
  String get orderUnassigned => 'Order unassigned.';

  @override
  String get orderAssigned => 'Order assigned.';

  @override
  String couldNotUpdateTheAssignment(Object e) {
    return 'Could not update the assignment: $e';
  }

  @override
  String get couldNotOpenTheMapOn => 'Could not open the map on this device.';

  @override
  String get messageTheCustomer => 'Message the customer';

  @override
  String get messageText => 'Message text';

  @override
  String get alsoSaveItAsANote => 'Also save it as a note to the customer';

  @override
  String get writeTheMessageText => 'Write the message text.';

  @override
  String get messageSent => 'Message sent.';

  @override
  String couldNotSendTheMessage(Object e) {
    return 'Could not send the message: $e';
  }

  @override
  String get theCustomerPhoneNumberIsNot =>
      'The customer phone number is not valid for WhatsApp.';

  @override
  String get couldNotOpenWhatsappOnThis =>
      'Could not open WhatsApp on this device.';

  @override
  String productCode(Object value) {
    return 'Product code: $value';
  }

  @override
  String quantity2(Object value, Object unitPriceLabel) {
    return 'Quantity: $value × $unitPriceLabel';
  }

  @override
  String get confirmPayment => 'Confirm payment';

  @override
  String get paymentConfirmedFromTheControlPanel =>
      'Payment confirmed from the control panel';

  @override
  String get rejectOrder => 'Reject order';

  @override
  String get orderRejectedFromTheControlPanel =>
      'Order rejected from the control panel';

  @override
  String get deliverOrderCompleted => 'Deliver order (completed)';

  @override
  String get orderDelivered => 'Order delivered';

  @override
  String get controlPanel => 'Control panel';

  @override
  String get adminPage => 'Admin page';

  @override
  String welcome2(Object value) {
    return 'Welcome$value';
  }

  @override
  String get aLiveViewOfStoreAnd =>
      'A live view of store and order performance.';

  @override
  String get todaySSales => 'Today\'s sales';

  @override
  String get todaySOrders => 'Today\'s orders';

  @override
  String get allOrders => 'All orders';

  @override
  String get storePerformanceIntelligence => 'Store performance (intelligence)';

  @override
  String get totalSessions => 'Total sessions';

  @override
  String get statusIndicators => 'Status indicators';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get manageOrders => 'Manage orders';

  @override
  String get reviewStatusesAndConfirmPayments =>
      'Review statuses and confirm payments.';

  @override
  String get courierReports => 'Courier reports';

  @override
  String get trackAssignedOrdersDailyDeliveriesAnd =>
      'Track assigned orders, daily deliveries and average delivery time.';

  @override
  String get flashOffers2 => 'Flash offers';

  @override
  String get scheduleTemporaryDiscountsAndCountdowns =>
      'Schedule temporary discounts and countdowns.';

  @override
  String get sectionOrder => 'Section order';

  @override
  String get controlWhichHomePageSectionsShow =>
      'Control which home page sections show and in what order.';

  @override
  String get advertisingBanners => 'Advertising banners';

  @override
  String get manageTheImageBannersOnThe =>
      'Manage the image banners on the home page.';

  @override
  String get productCategories => 'Product categories';

  @override
  String get manageCategoriesAndOrderTheProducts =>
      'Manage categories and order the products in them.';

  @override
  String get reviewModeration => 'Review moderation';

  @override
  String get approveOrDeleteCustomerReviews =>
      'Approve or delete customer reviews.';

  @override
  String get sendAManualNotification => 'Send a manual notification';

  @override
  String get sendTargetedOrGeneralAlertsTo =>
      'Send targeted or general alerts to users.';

  @override
  String get citiesAndShipping => 'Cities and shipping';

  @override
  String get editShippingPricesAndEnableAreas =>
      'Edit shipping prices and enable areas.';

  @override
  String get setTheAddressesThatReceiveNew =>
      'Set the addresses that receive new orders automatically.';

  @override
  String get apiConnectionCheck => 'API connection check';

  @override
  String get quickDiagnosisOfTheProductsAnd =>
      'Quick diagnosis of the products and categories connection.';

  @override
  String get refreshDataNow => 'Refresh data now';

  @override
  String get leaveTheControlPanel => 'Leave the control panel';

  @override
  String get todaySSummary => 'Today\'s summary';

  @override
  String ordersToday(Object todayOrdersCount) {
    return 'Orders today: $todayOrdersCount';
  }

  @override
  String get all => 'All';

  @override
  String get noOrders => 'No orders';

  @override
  String get cancelledFailed => 'Cancelled/Failed';

  @override
  String get noOrdersAwaitingVerification => 'No orders awaiting verification';

  @override
  String ordersAwaitingVerification(Object value) {
    return '$value orders awaiting verification';
  }

  @override
  String get confirming => 'Confirming...';

  @override
  String get pleaseWait2 => 'Please wait';

  @override
  String get error2 => 'Error';

  @override
  String get rejecting => 'Rejecting...';

  @override
  String get rejected2 => 'Rejected';

  @override
  String get customer => 'Customer';

  @override
  String get amount2 => 'Amount';

  @override
  String get paymentReceipt => 'Payment receipt:';

  @override
  String note(Object value) {
    return 'Note: $value';
  }

  @override
  String confirmPaymentForOrder(Object value) {
    return 'Confirm payment for order #$value?';
  }

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get rejectPayment => 'Reject payment';

  @override
  String get writeTheRejectionReason => 'Write the rejection reason:';

  @override
  String get rejectionReason => 'Rejection reason *';

  @override
  String get exampleTheReceiptIsUnreadable =>
      'Example: the receipt is unreadable';

  @override
  String get writeTheRejectionReasonAtLeast =>
      'Write the rejection reason (at least 5 characters)';

  @override
  String receiptForOrder(Object orderId) {
    return 'Receipt for order #$orderId';
  }

  @override
  String get noShippingAreasAdded => 'No shipping areas added.';

  @override
  String get deleteArea => 'Delete area';

  @override
  String delete(Object value) {
    return 'Delete \"$value\"?';
  }

  @override
  String get editArea => 'Edit area';

  @override
  String get addArea => 'Add area';

  @override
  String get areaName => 'Area name';

  @override
  String get deliveryPrice => 'Delivery price';

  @override
  String get sortOrder => 'Sort order';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get storeIntelligence => 'Store intelligence';

  @override
  String get orders => 'Orders';

  @override
  String get store => 'Store';

  @override
  String get homeSections => 'Home sections';

  @override
  String get quickOffers => 'Quick offers';

  @override
  String get reviews => 'Reviews';

  @override
  String get categoryOrder => 'Category order';

  @override
  String get management2 => 'Management';

  @override
  String get coupons => 'Coupons';

  @override
  String get supportInbox => 'Support inbox';

  @override
  String get sendNotifications => 'Send notifications';

  @override
  String get notificationSettings => 'Notification settings';

  @override
  String get backToTheStore => 'Back to the store';

  @override
  String get couldNotLoadTheSupportInbox2 =>
      'Could not load the support inbox.';

  @override
  String get noMatchingTickets => 'No matching tickets.';

  @override
  String get searchByTicketNumberPhoneOr =>
      'Search by ticket number, phone or subject';

  @override
  String get awaitingCustomer => 'Awaiting customer';

  @override
  String get resolved => 'Resolved';

  @override
  String get technical => 'Technical';

  @override
  String get assignment => 'Assignment';

  @override
  String get assignedToMe => 'Assigned to me';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get openTickets => 'Open tickets';

  @override
  String get slaBreaches => 'SLA breaches';

  @override
  String get averageFirstResponseMin => 'Average first response (min)';

  @override
  String get averageRating => 'Average rating';

  @override
  String unread(Object value) {
    return 'Unread: $value';
  }

  @override
  String get slaAlert => 'SLA alert';

  @override
  String get noteSaved => 'Note saved.';

  @override
  String get replySent => 'Reply sent.';

  @override
  String get changesSaved => 'Changes saved.';

  @override
  String get couldNotSaveTheChanges => 'Could not save the changes.';

  @override
  String get internalNoteSaved => 'Internal note saved.';

  @override
  String get closeThisTicket => 'Close this ticket?';

  @override
  String get ticketClosed => 'Ticket closed.';

  @override
  String get couldNotCloseTheTicket => 'Could not close the ticket.';

  @override
  String get conversation => 'Conversation';

  @override
  String get assignStaffMemberUserId => 'Assign staff member (User ID)';

  @override
  String get tagsCommaSeparated => 'Tags (comma separated)';

  @override
  String get replyToTheCustomer => 'Reply to the customer';

  @override
  String get chooseASavedReply => 'Choose a saved reply';

  @override
  String get writeYourReplyHere => 'Write your reply here...';

  @override
  String get sendReply => 'Send reply';

  @override
  String get sendAsNote => 'Send as note';

  @override
  String get internalNotes => 'Internal notes';

  @override
  String get addAnInternalNoteTheCustomer =>
      'Add an internal note the customer cannot see';

  @override
  String get saveNote => 'Save note';

  @override
  String get internalNote => 'Internal note';

  @override
  String get system => 'System';

  @override
  String get image => 'Image';

  @override
  String get orderAssignmentDecision => 'Order assignment decision';

  @override
  String order2(Object orderId) {
    return 'Order #$orderId';
  }

  @override
  String get amountToCollect => 'Amount to collect';

  @override
  String get expiresIn => 'Expires in';

  @override
  String get timeExpired => 'Time expired';

  @override
  String get internalLink => 'Internal link';

  @override
  String get acceptOrder => 'Accept order';

  @override
  String pickupTime(Object value) {
    return 'Pickup time: $value';
  }

  @override
  String get theTimeToRespondToThis =>
      'The time to respond to this assignment has expired.';

  @override
  String get orderAccepted => 'Order accepted.';

  @override
  String get orderRejected => 'Order rejected.';

  @override
  String couldNotAutomaticallyYouCanRetry(Object action) {
    return 'Could not automatically $action. You can retry manually.';
  }

  @override
  String couldNotCompleteTheRequest2(Object error) {
    return 'Could not complete the request: $error';
  }

  @override
  String get courierDashboard => 'Courier dashboard';

  @override
  String assignedOrders(Object value) {
    return 'Assigned orders ($value)';
  }

  @override
  String get checkingLocation => 'Checking location...';

  @override
  String get locationServiceIsOff => 'Location service is off';

  @override
  String get locationPermissionRequired => 'Location permission required';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Location permission permanently denied';

  @override
  String get couldNotCheckTheLocation => 'Could not check the location';

  @override
  String get locationIsReady => 'Location is ready';

  @override
  String get pleaseWaitWhileWeCheckThe =>
      'Please wait while we check the location permission.';

  @override
  String get turnOnLocationServicesToSee =>
      'Turn on location services to see delivery orders.';

  @override
  String get courierOrdersCannotBeShownWithout =>
      'Courier orders cannot be shown without location permission.';

  @override
  String get thePermissionWasPermanentlyDeniedOpen =>
      'The permission was permanently denied. Open the app settings and allow location.';

  @override
  String get courierWorkCannotContinueUntilLocation =>
      'Courier work cannot continue until location is enabled and allowed.';

  @override
  String get enableLocation => 'Enable location';

  @override
  String get availability => 'Availability';

  @override
  String totalCollected(Object value) {
    return 'Total collected: $value';
  }

  @override
  String get youAreNowAvailableToReceive =>
      'You are now available to receive orders.';

  @override
  String get youAreNowUnavailableAndWill =>
      'You are now unavailable and will not be assigned new orders.';

  @override
  String get switchToUnavailable => 'Switch to unavailable';

  @override
  String get switchToAvailable => 'Switch to available';

  @override
  String get noOrdersAreAssignedToYou => 'No orders are assigned to you.';

  @override
  String customer2(Object value) {
    return 'Customer: $value';
  }

  @override
  String get call => 'Call';

  @override
  String get messageOnWhatsapp => 'Message on WhatsApp';

  @override
  String address(Object value) {
    return 'Address: $value';
  }

  @override
  String amountToCollect2(Object value, Object value2) {
    return 'Amount to collect: $value $value2';
  }

  @override
  String get collectionConfirmedLocked => 'Collection confirmed (locked).';

  @override
  String get collectionNotConfirmedYet => 'Collection not confirmed yet.';

  @override
  String get amountCollectedThroughShamCash =>
      'Amount collected through Sham Cash';

  @override
  String get startDelivery => 'Start delivery';

  @override
  String get unassign => 'Unassign';

  @override
  String get confirmPaymentCollection => 'Confirm payment collection';

  @override
  String get openNavigation => 'Open navigation';

  @override
  String get thisOrderIsNotCashOn => 'This order is not cash on delivery.';

  @override
  String msgRequired2(Object value, Object value2) {
    return 'Required: $value $value2';
  }

  @override
  String get collectedAmount => 'Collected amount';

  @override
  String get enterTheCollectedAmount => 'Enter the collected amount.';

  @override
  String get invalidAmountFormat => 'Invalid amount format.';

  @override
  String theEnteredAmountDoesNotMatch(
    Object expectedText,
    Object currency,
    Object submittedText,
  ) {
    return 'The entered amount does not match. Required $expectedText $currency, entered $submittedText $currency.';
  }

  @override
  String get youAreNowAvailable => 'You are now available.';

  @override
  String get youAreNowUnavailable => 'You are now unavailable.';

  @override
  String couldNotUpdateAvailability(Object e) {
    return 'Could not update availability: $e';
  }

  @override
  String couldNotUpdateTheOrderStatus(Object e) {
    return 'Could not update the order status: $e';
  }

  @override
  String get unassignThisOrderFromYourselfManagement =>
      'Unassign this order from yourself? Management will be notified.';

  @override
  String get goBack => 'Go back';

  @override
  String get yesUnassign => 'Yes, unassign';

  @override
  String couldNotUnassign(Object e) {
    return 'Could not unassign: $e';
  }

  @override
  String get couldNotOpenNavigationOnThis =>
      'Could not open navigation on this device.';

  @override
  String get couldNotConfirmTheCollectionPlease =>
      'Could not confirm the collection. Please try again.';

  @override
  String amountMismatchRequiredEntered(
    Object expected,
    Object currency,
    Object received,
  ) {
    return 'Amount mismatch. Required $expected $currency, entered $received $currency.';
  }

  @override
  String get theAmountDoesNotMatchThe =>
      'The amount does not match the required value. Please review.';

  @override
  String theAmountDoesNotMatchThe2(Object expected, Object currency) {
    return 'The amount does not match the required value. Required $expected $currency.';
  }

  @override
  String get theAmountDoesNotMatchThe3 =>
      'The amount does not match the required value.';

  @override
  String get theDeliveryInterfaceIsNotEnabled =>
      'The delivery interface is not enabled on the server.';

  @override
  String get yourAccountIsNotAllowedTo =>
      'Your account is not allowed to access the courier dashboard.';

  @override
  String get couldNotLoadTheCourierDashboard =>
      'Could not load the courier dashboard.';

  @override
  String courierNumber(Object id) {
    return 'Courier #$id';
  }

  @override
  String get announcementWord => 'Announcement';

  @override
  String greetingNameSuffix(Object name) {
    return ', $name';
  }

  @override
  String phoneWithValue(Object phone) {
    return 'Phone: $phone';
  }

  @override
  String get electronicMethod => 'Sham Cash online payment';

  @override
  String get electronicTitle => 'Online payment';

  @override
  String get electronicPaid => 'Payment confirmed';

  @override
  String get electronicRefundPending =>
      'A refund of this payment is being processed';

  @override
  String get electronicRefunded => 'This payment was refunded';

  @override
  String get electronicPending => 'Waiting for payment confirmation';

  @override
  String get electronicFailed => 'The payment did not complete';

  @override
  String get electronicExpired => 'The payment link expired';

  @override
  String get electronicNoDetails =>
      'No pending payment details for this order. Check My Orders.';

  @override
  String get electronicCannotOpen =>
      'Could not open the payment page on this device.';

  @override
  String get electronicStatusError =>
      'Could not check the payment. Do not pay again until the result is known.';

  @override
  String get electronicOpenPage => 'Open payment page';

  @override
  String get electronicRetry => 'Try the payment again';

  @override
  String get electronicCheck => 'Check status';

  @override
  String electronicResume(Object order) {
    return 'You have an unfinished payment for order #$order';
  }

  @override
  String get electronicBillInfo =>
      'Lexi Mega Store — the bill is valid for 10 minutes. To open ShamCash directly, use app version 2.2.5 or later';

  @override
  String electronicOrder(Object order) {
    return 'Order #$order';
  }

  @override
  String electronicReference(Object reference) {
    return 'Payment reference: $reference';
  }

  @override
  String electronicAdminState(Object state) {
    return 'State: $state';
  }

  @override
  String electronicAdminAmounts(Object amount, Object refunded) {
    return 'Amount: $amount • Refunded: $refunded';
  }

  @override
  String get electronicRefund => 'Refund';

  @override
  String get electronicRefundAmount => 'Refund amount';

  @override
  String get electronicRefundReason => 'Refund reason';

  @override
  String get electronicRefundConfirm => 'Confirm refund';

  @override
  String get electronicRefundMissing => 'Enter a valid amount and a reason.';

  @override
  String get electronicRefundUnknown =>
      'The refund was not confirmed. Check the payment state before trying again.';

  @override
  String get electronicClose => 'Close';
}
