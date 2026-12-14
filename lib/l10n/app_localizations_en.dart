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
}
