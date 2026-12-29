<?php

declare(strict_types=1);

require __DIR__ . '/support/wp_stubs.php';
require __DIR__ . '/support/wc_stubs.php';

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
require $includes . 'class-localization.php';
require $includes . 'class-notification-i18n.php';

$t = static fn(string $s): string => Lexi_Notification_I18n::translate_text($s);

lexi_check('Your order has been approved' === $t('تمت الموافقة على طلبك'), 'exact title');
lexi_check('Your order #123 has been approved and will be prepared for shipping.' === $t('طلبك رقم #123 تمت الموافقة عليه وسيتم تجهيزه للشحن.'), 'approved body');
lexi_check('Your order #55 has been delivered successfully.' === $t('تم تسليم طلبك رقم #55 بنجاح.'), 'delivered body');
lexi_check('Your order #55 has been delivered successfully. Thank you for shopping with us.' === $t('تم تسليم طلبك رقم #55 بنجاح. شكراً لتسوقك معنا.'), 'longer delivered body wins');
lexi_check('A new order #9 was placed, worth SYP 12,500' === $t('تم إنشاء طلب جديد رقم #9 بقيمة 12,500 ل.س'), 'amount');
lexi_check('Order #7 status was updated to: Processing' === $t('تم تحديث حالة الطلب رقم #7 إلى: قيد التجهيز'), 'status label');
lexi_check('Your order #8 has been shipped with courier Ali. Contact number: not available' === $t('تم شحن طلبك رقم #8 مع المندوب Ali. رقم التواصل: غير متوفر'), 'courier');
lexi_check('Your order #3 has been accepted and will be prepared. Admin note: يرجى الانتظار' === $t('تم قبول طلبك رقم #3 وسيتم تجهيزه. ملاحظة الإدارة: يرجى الانتظار'), 'admin note keeps its words');
lexi_check('A new message arrived in ticket T-100.' === $t('وصلت رسالة جديدة في التذكرة T-100.'), 'ticket');
lexi_check('' === $t('عرض خاص اليوم'), 'unknown Arabic stays unknown');
lexi_check('' === $t('Hello'), 'English is left alone');
lexi_check('' === $t(''), 'empty');

Lexi_Localization::set_current('ar');
lexi_check('تم رفض طلبك' === Lexi_Notification_I18n::localize('تم رفض طلبك'), 'Arabic request untouched');
update_option('lexi_bilingual_content_enabled', 'yes');
Lexi_Localization::set_current('en');
lexi_check('Your order has been rejected' === Lexi_Notification_I18n::localize('تم رفض طلبك'), 'English request translated');
lexi_check('عرض خاص اليوم' === Lexi_Notification_I18n::localize('عرض خاص اليوم'), 'unknown falls back to Arabic');

echo "notification_i18n_test: OK\n";
