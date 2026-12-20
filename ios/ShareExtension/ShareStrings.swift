import Foundation

enum ShareStrings {
    static func text(_ en: String, _ ar: String) -> String {
        SharingSessionStore.isArabic ? ar : en
    }
    static var title: String { text("Send location to", "إرسال الموقع إلى") }
    static var cancel: String { text("Cancel", "إلغاء") }
    static var send: String { text("Send", "إرسال") }
    static var retry: String { text("Try again", "إعادة المحاولة") }
    static var login: String {
        text("Open Roadik and sign in, then share the link again.",
             "افتح Roadik وسجّل الدخول، ثم شارك الرابط مرة أخرى.")
    }
    static var invalid: String {
        text("Please share a valid Google Maps location link.",
             "المشاركة تحتاج رابط موقع صالح من Google Maps.")
    }
    static var empty: String {
        text("No open conversations to share with.", "لا توجد محادثات مفتوحة لإرسال الموقع إليها.")
    }
    static var failed: String {
        text("Unable to load conversations. Please try again.", "تعذر تحميل المحادثات. حاول مرة أخرى.")
    }
    static var sendFailed: String {
        text("Unable to send. Check your connection and try again.",
             "تعذر الإرسال. تحقق من الاتصال وحاول مرة أخرى.")
    }
}
