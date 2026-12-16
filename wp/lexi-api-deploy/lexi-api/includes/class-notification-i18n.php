<?php
/**
 * English wording for the notifications the server writes itself.
 *
 * The server composes most notifications in Arabic (order updates, support
 * replies, delivery events). This class keeps the matching English wording so
 * a push or an inbox row can be shown in the language of the app that reads it.
 * Anything it does not know stays in Arabic, so nothing is ever lost.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Notification_I18n
{
    /** @var array<string,string> exact Arabic text => English text */
    private static $exact = array(
        'طلب جديد' => 'New order',
        'تم استلام طلبك' => 'Your order has been received',
        'تم تحديث حالة طلب' => 'Order status updated',
        'تمت الموافقة على طلبك' => 'Your order has been approved',
        'تم تسليم طلبك' => 'Your order has been delivered',
        'تم رفض طلبك' => 'Your order has been rejected',
        'الطلب في الطريق إليك' => 'Your order is on its way',
        'تم تحديث حالة طلبك' => 'Your order status was updated',
        'طلب جديد - الدفع عند الاستلام' => 'New order - cash on delivery',
        'طلب جديد - إيصال شام كاش مرفوع' => 'New order - ShamCash receipt uploaded',
        'تم قبول طلبك' => 'Your order has been accepted',
        'تم تسليم الطلب' => 'Order delivered',
        'تم شحن طلبك' => 'Your order has been shipped',
        'إلغاء إسناد طلب' => 'Order unassigned',
        'انتهاء مهلة الإسناد' => 'Assignment timed out',
        'تذكرة دعم جديدة' => 'New support ticket',
        'رسالة جديدة في تذكرة دعم' => 'New message in a support ticket',
        'مرفق جديد في تذكرة دعم' => 'New attachment in a support ticket',
        'رد جديد على تذكرتك' => 'New reply to your ticket',
        'اختبار إشعارات Lexi' => 'Lexi notification test',
        'تم قبول طلبك.' => 'Your order has been accepted.',
        'تم رفض طلبك.' => 'Your order has been rejected.',
        'تمت إضافة رد جديد من فريق الدعم.' => 'A new reply was added by the support team.',
        'تم إنشاء تذكرة دعم جديدة وتحتاج المتابعة.' => 'A new support ticket was created and needs follow-up.',
        'هذا إشعار اختبار من لوحة التحكم.' => 'This is a test notification from the dashboard.',
    );

    /** @var array<string,string> order status label (Arabic) => English */
    private static $status = array(
        'قيد الانتظار' => 'Pending',
        'قيد التجهيز' => 'Processing',
        'معلق' => 'On hold',
        'مكتمل' => 'Completed',
        'ملغي' => 'Cancelled',
        'مسترجع' => 'Refunded',
        'فاشل' => 'Failed',
    );

    /** @var array<int,array{0:string,1:string}> regex (over Arabic) => English template ($1..$n) */
    private static $patterns = array(
        array('/^تم إنشاء طلب جديد رقم #(\S+) بقيمة (.+)$/u', 'A new order #$1 was placed, worth $2'),
        array('/^تم استلام طلبك رقم #(\S+) وسنقوم بمراجعته قريبًا\.?$/u', 'We received your order #$1 and will review it shortly.'),
        array('/^تم تحديث حالة الطلب رقم #(\S+) إلى: (.+)$/u', 'Order #$1 status was updated to: $2'),
        array('/^طلبك رقم #(\S+) تمت الموافقة عليه وسيتم تجهيزه للشحن\.?$/u', 'Your order #$1 has been approved and will be prepared for shipping.'),
        array('/^تم تسليم طلبك رقم #(\S+) بنجاح\. شكراً لتسوقك معنا\.?$/u', 'Your order #$1 has been delivered successfully. Thank you for shopping with us.'),
        array('/^تم تسليم طلبك رقم #(\S+) بنجاح\.?$/u', 'Your order #$1 has been delivered successfully.'),
        array('/^تم تسليم طلبك رقم #(\S+) وتأكيد دفع المبلغ\.?$/u', 'Your order #$1 has been delivered and the payment was confirmed.'),
        array('/^طلبك رقم #(\S+) تم رفضه\. يمكنك التواصل مع الدعم للمساعدة\.?$/u', 'Your order #$1 was rejected. You can contact support for help.'),
        array('/^طلبك رقم #(\S+) مع المندوب وفي الطريق إليك الآن\.?$/u', 'Your order #$1 is with the courier and on its way to you now.'),
        array('/^تم تحديث حالة طلبك رقم #(\S+)\.?$/u', 'Your order #$1 status was updated.'),
        array('/^تم إنشاء الطلب رقم #(\S+)\.?$/u', 'Order #$1 was created.'),
        array('/^تم إنشاء طلب جديد رقم #(\S+) بالدفع عند الاستلام\.?$/u', 'A new cash-on-delivery order #$1 was placed.'),
        array('/^تم رفع إيصال شام كاش للطلب رقم #(\S+)\.?$/u', 'A ShamCash receipt was uploaded for order #$1.'),
        array('/^تم قبول طلبك رقم #(\S+) وسيتم تجهيزه\.?$/u', 'Your order #$1 has been accepted and will be prepared.'),
        array('/^تم رفض طلبك رقم #(\S+)\. يرجى التواصل معنا إذا كان هناك خطأ\.?$/u', 'Your order #$1 was rejected. Please contact us if this is a mistake.'),
        array('/^تم شحن طلبك رقم #(\S+) مع المندوب (.+)\. رقم التواصل: (.+)$/u', 'Your order #$1 has been shipped with courier $2. Contact number: $3'),
        array('/^قام المندوب (.+) بإلغاء إسناد الطلب #(\S+)$/u', 'Courier $1 unassigned order #$2'),
        array('/^انتهت مهلة إسناد الطلب #(\S+) وأصبح جاهزاً لإعادة الإسناد\.?$/u', 'The assignment of order #$1 timed out and it is ready to be reassigned.'),
        array('/^وصلت رسالة جديدة في التذكرة (\S+?)\.?$/u', 'A new message arrived in ticket $1.'),
        array('/^تم رفع مرفق جديد في التذكرة (\S+?)\.?$/u', 'A new attachment was uploaded to ticket $1.'),
    );

    /**
     * English wording for one Arabic notification text, or '' when unknown.
     */
    public static function translate_text(string $arabic): string
    {
        $text = trim($arabic);
        if ('' === $text || !preg_match('/[\x{0600}-\x{06FF}]/u', $text)) {
            return '';
        }

        // The admin note the server appends to a decision keeps the admin's own words.
        $suffix = '';
        if (preg_match('/^(.*?) ملاحظة الإدارة: (.*)$/us', $text, $m)) {
            $text = trim($m[1]);
            $suffix = ' Admin note: ' . $m[2];
        }

        $english = '';
        if (isset(self::$exact[$text])) {
            $english = self::$exact[$text];
        } else {
            foreach (self::$patterns as $pair) {
                if (preg_match($pair[0], $text, $m)) {
                    $english = $pair[1];
                    foreach ($m as $i => $value) {
                        if (0 === $i) {
                            continue;
                        }
                        $english = str_replace('$' . $i, self::localize_fragment($value), $english);
                    }
                    break;
                }
            }
        }

        return '' === $english ? '' : $english . $suffix;
    }

    /**
     * Pair of [title, body] in English; either may be '' when unknown.
     *
     * @return array{0:string,1:string}
     */
    public static function translate_pair(string $title_ar, string $body_ar): array
    {
        return array(self::translate_text($title_ar), self::translate_text($body_ar));
    }

    /**
     * Translate an in-app row for the current request language. Arabic is
     * returned untouched unless English is requested and the wording is known.
     */
    public static function localize(string $arabic): string
    {
        if (!class_exists('Lexi_Localization') || 'en' !== Lexi_Localization::current()) {
            return $arabic;
        }
        $english = self::translate_text($arabic);
        return '' !== $english ? $english : $arabic;
    }

    /** Amounts and order-status words inside a sentence. */
    private static function localize_fragment(string $value): string
    {
        $value = trim($value);
        if (isset(self::$status[$value])) {
            return self::$status[$value];
        }
        if ('غير متوفر' === $value) {
            return 'not available';
        }
        if ('المندوب' === $value) {
            return 'the courier';
        }
        return (string) preg_replace('/^([\d.,]+)\s*ل\.س$/u', 'SYP $1', $value);
    }
}
