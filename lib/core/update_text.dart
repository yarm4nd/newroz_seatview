import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import 'translator.dart';

const _labels = <String, List<String>>{
  'Jan': ['کانوونی دووەم', 'كانون الثاني'],
  'Feb': ['شوبات', 'شباط'],
  'Mar': ['ئازار', 'آذار'],
  'Apr': ['نیسان', 'نيسان'],
  'May': ['ئایار', 'أيار'],
  'Jun': ['حوزەیران', 'حزيران'],
  'Jul': ['تەممووز', 'تموز'],
  'Aug': ['ئاب', 'آب'],
  'Sep': ['ئەیلوول', 'أيلول'],
  'Oct': ['تشرینی یەکەم', 'تشرين الأول'],
  "Earn 100 points per match after gate entry. Use your account phone when booking. Unlocked designs are yours to switch between.":
      [
    "دوای چوونەژوورەوە بۆ هەر یارییەک ١٠٠ خاڵ وەردەگریت. بە ژمارەی هەژمارەکەت حجز بکە. دەتوانیت دیزاینە کراوەکان بگۆڕیت.",
    "اكسب ١٠٠ نقطة لكل مباراة بعد الدخول. احجز برقم هاتف حسابك. يمكنك التبديل بين التصاميم المفتوحة."
  ],
  "Revenue bars compare with the highest grossing match. Entry shows scanned tickets as a share of sales.":
      [
    "داهات بە بەراورد بە پڕداهاتترین یاری پیشان دەدرێت. چوونەژوورەوە ڕێژەی بلیتە سکانکراوەکانە لە کۆی فرۆشراوەکان.",
    "تقارن الأعمدة الإيرادات بأعلى مباراة دخلاً. يوضح الدخول نسبة التذاكر الممسوحة من المبيعات."
  ],
  "No matching ticket for your profile phone. Check My tickets for other bookings.":
      [
    "بۆ ژمارەی مۆبایلی هەژمارەکەت بلیت نەدۆزرایەوە. بڕوانە «بلیتەکانم».",
    "لا توجد تذكرة برقم هاتف حسابك. راجع «تذاكري» للحجوزات الأخرى."
  ],
  "Could not connect. Check Firebase configuration, network and phone permissions.":
      [
    "پەیوەندی سەرکەوتوو نەبوو. ڕێکخستنی Firebase و ئینتەرنێت و مۆڵەتەکان بپشکنە.",
    "تعذر الاتصال. تحقق من إعدادات Firebase والشبكة وأذونات الهاتف."
  ],
  "One or more seats were just booked by someone else. Please choose again.": [
    "کورسییەک یان زیاتر حجز کرا. دووبارە هەڵبژێرە.",
    "حُجز مقعد أو أكثر. اختر مجدداً."
  ],
  "Show this QR code at the gate. Turn the screen brightness up.": [
    "ئەم کۆدە لە دەروازە پیشان بدە و ڕووناکی شاشە زیاد بکە.",
    "اعرض هذا الرمز عند البوابة وارفع سطوع الشاشة."
  ],
  "Point the camera at the ticket QR code, or type the code:": [
    "کامێرا بگرە بەرامبەر کۆدی QR یان کۆدەکە بنووسە",
    "وجّه الكاميرا إلى رمز QR أو اكتب الرمز"
  ],
  "Seat unavailable. Check connection and the 6-seat limit.": [
    "کورسی بەردەست نییە. پەیوەندی و سنووری ٦ کورسی بپشکنە.",
    "المقعد غير متاح. تحقق من الاتصال وحد ٦ مقاعد."
  ],
  "Entry unconfirmed. Check staff key and connection.": [
    "چوونەژوورەوە پشتڕاست نەکرایەوە. کلیلی ستاف و پەیوەندی بپشکنە.",
    "لم يتأكد الدخول. تحقق من مفتاح الموظف والاتصال."
  ],
  "Unable to load. Check staff key and connection.": [
    "بارکردن سەرکەوتوو نەبوو. کلیلی ستاف و پەیوەندی بپشکنە.",
    "تعذر التحميل. تحقق من مفتاح الموظف والاتصال."
  ],
  "Score updates and final results on this device": [
    "گۆڕانی ئەنجام و ئەنجامی کۆتایی لەم ئامێرە",
    "تحديثات الأهداف والنتائج النهائية على هذا الجهاز"
  ],
  "No group available or six-seat limit reached.": [
    "کورسیی تەنیشت یەک نییە یان گەیشتوویتە سنووری ٦ کورسی.",
    "لا توجد مقاعد متجاورة أو بلغت حد ٦ مقاعد."
  ],
  "Mobile push is available on Android and iOS.": [
    "ئاگادارکردنەوە لە ئەندرۆید و ئای ئۆ ئێس بەردەستە.",
    "الإشعارات متاحة على أندرويد وiOS."
  ],
  "Connect the shared server for push alerts.": [
    "بۆ ئاگادارکردنەوە بە سێرڤەری هاوبەش ببەستەرەوە.",
    "اتصل بالخادم المشترك لتفعيل الإشعارات."
  ],
  "Club updates · refreshes every 5 seconds": [
    "هەواڵی یانە · هەر ٥ چرکە نوێ دەبێتەوە",
    "تحديثات النادي كل ٥ ثوانٍ"
  ],
  "360° simulation  ·  Drag to look around": [
    "دیمەنی ٣٦٠ پلەیی · بۆ سەیرکردن ڕابکێشە",
    "محاكاة ٣٦٠ درجة · اسحب للنظر حولك"
  ],
  "Could not save your booking. Try again.": [
    "حجز پاشەکەوت نەکرا. دووبارە هەوڵ بدە.",
    "تعذر حفظ الحجز. حاول مجدداً."
  ],
  "Allow notifications in phone settings.": [
    "لە ڕێکخستنەکانی مۆبایل ڕێگە بە ئاگادارکردنەوە بدە.",
    "اسمح بالإشعارات في إعدادات الهاتف."
  ],
  "Enter your FIB account or phone number": [
    "هەژماری FIB یان ژمارەی مۆبایل بنووسە",
    "أدخل حساب FIB أو رقم الهاتف"
  ],
  "Hold ended. Go back to select seats.": [
    "کاتی گرتنی کورسی تەواو بوو. بگەڕێوە و کورسی هەڵبژێرە.",
    "انتهى الحجز المؤقت. ارجع لاختيار المقاعد."
  ],
  "Check-ins unavailable. Tap refresh.": [
    "ئامادەبوونەکان بەردەست نین. نوێی بکەرەوە.",
    "سجل الحضور غير متاح. اضغط على التحديث."
  ],
  "Staff score updates appear here.": [
    "ئەنجامەکانی ستافی یانە لێرە دەردەکەون.",
    "تظهر هنا تحديثات النتائج من فريق النادي."
  ],
  "Local updates · Admin → Matches": [
    "نوێکاریی ناوخۆیی · بەڕێوەبەر ← یارییەکان",
    "تحديثات محلية · الإدارة ← المباريات"
  ],
  "Check staff key and connection": [
    "کلیلی ستاف و پەیوەندی بپشکنە",
    "تحقق من مفتاح الموظف والاتصال"
  ],
  "Drag to rotate • Pinch to zoom": [
    "بۆ سوڕاندن ڕابکێشە • بە دوو پەنجە گەورە بکە",
    "اسحب للتدوير • استخدم إصبعين للتكبير"
  ],
  "Please enter your phone number": [
    "ژمارەی مۆبایلەکەت بنووسە",
    "أدخل رقم هاتفك"
  ],
  "Ticket invalid for this match.": [
    "بلیت بۆ ئەم یارییە دروست نییە.",
    "التذكرة غير صالحة لهذه المباراة."
  ],
  "Sign in to see your passport.": [
    "بۆ بینینی پاسپۆرتەکەت بچۆ ژوورەوە.",
    "سجّل الدخول لعرض جوازك."
  ],
  "Check-ins, points & rewards": [
    "ئامادەبوون، خاڵ و خەڵات",
    "الحضور والنقاط والمكافآت"
  ],
  "Please enter your full name": ["ناوی تەواوت بنووسە", "أدخل اسمك الكامل"],
  "Offline · Last known score": [
    "ئینتەرنێت نییە · دوایین ئەنجام",
    "غير متصل · آخر نتيجة معروفة"
  ],
  "Subscribed to club scores.": [
    "ئاگادارکردنەوەی ئەنجامەکان چالاک کرا.",
    "تم تفعيل إشعارات النتائج."
  ],
  "Connection lost · Retrying": [
    "پەیوەندی پچڕا · دووبارە هەوڵ دەدرێت",
    "انقطع الاتصال · جارٍ إعادة المحاولة"
  ],
  "Enter a valid phone number": [
    "ژمارەیەکی دروست بنووسە",
    "أدخل رقم هاتف صحيحاً"
  ],
  "Enter your FastPay number": ["ژمارەی فاستپەی بنووسە", "أدخل رقم فاست باي"],
  "No events published yet.": [
    "هێشتا هیچ ڕووداوێک بڵاو نەکراوەتەوە.",
    "لم تُنشر أحداث بعد."
  ],
  "Match push notifications": [
    "ئاگادارکردنەوەی یاری لە مۆبایل",
    "إشعارات المباريات على الهاتف"
  ],
  "Sulaymaniyah · Open map": [
    "سلێمانی · نەخشە بکەرەوە",
    "السليمانية · افتح الخريطة"
  ],
  "Lineups & match details": [
    "پێکهاتە و وردەکاریی یاری",
    "التشكيلة وتفاصيل المباراة"
  ],
  "Use scores from 0 to 99": [
    "ئەنجام لە ٠ تا ٩٩ بنووسە",
    "أدخل نتيجة بين ٠ و٩٩"
  ],
  "NEWROZ FC   /   FAN ID": [
    "یانەی نەورۆز / ناسنامەی هاندەر",
    "نادي نوروز / هوية المشجع"
  ],
  "Booking confirmed via": ["حجز پشتڕاست کرایەوە لە ڕێگەی", "تأكد الحجز عبر"],
  "NEWROZ  /  MATCH HUB": [
    "نەورۆز  /  ناوەندی یاری",
    "نوروز  /  مركز المباريات"
  ],
  "No tickets sold yet.": [
    "هێشتا هیچ بلیتێک نەفرۆشراوە.",
    "لم تُبع تذاكر بعد."
  ],
  "Shared ticket sales": ["فرۆشی هاوبەشی بلیت", "مبيعات التذاكر المشتركة"],
  "Enter your details": ["زانیارییەکانت بنووسە", "أدخل بياناتك"],
  "Live match center": ["ناوەندی ڕاستەوخۆی یاری", "مركز المباراة المباشر"],
  "Match performance": ["ئاماری یاری", "إحصاءات المباراة"],
  "Review your seats": ["کورسییەکانت بپشکنە", "راجع مقاعدك"],
  "No seats selected": ["هیچ کورسییەک هەڵنەبژێردراوە", "لم تُحدد مقاعد"],
  "Name is too short": ["ناوەکە زۆر کورتە", "الاسم قصير جداً"],
  "Please enter your": ["تکایە بنووسە", "يرجى إدخال"],
  "Select gate match": ["یارییەکە هەڵبژێرە", "اختر مباراة البوابة"],
  "Product previews": ["وێنەی نموونەی بەرهەمەکان", "صور توضيحية للمنتجات"],
  "Passport rewards": ["خەڵاتەکانی پاسپۆرت", "مكافآت الجواز"],
  "matches attended": ["یاری بە ئامادەبوون", "مباراة حضرتها"],
  "This device only": ["تەنها ئەم ئامێرە", "هذا الجهاز فقط"],
  "Staff access key": ["کلیلی چوونەژوورەوەی ستاف", "مفتاح دخول الموظف"],
  "Enjoy the match!": ["چێژ لە یارییەکە وەربگرە!", "استمتع بالمباراة!"],
  "Map unavailable": ["نەخشە بەردەست نییە", "الخريطة غير متاحة"],
  "Event or scorer": ["ڕووداو یان گۆڵکار", "الحدث أو مسجل الهدف"],
  "Confirm booking": ["پشتڕاستکردنەوەی حجز", "تأكيد الحجز"],
  "Shorta Baghdad": ["شورتەی بەغدا", "الشرطة العراقي"],
  "Newroz Stadium": ["یاریگای نەورۆز", "ملعب نوروز"],
  "Open gate pass": ["بلیتی چوونەژوورەوە بکەرەوە", "عرض تذكرة الدخول"],
  "Match timeline": ["ڕووداوەکانی یاری", "أحداث المباراة"],
  "View in 360° ↗": ["بینینی ٣٦٠ پلە ↖", "عرض ٣٦٠ درجة ↖"],
  "INVALID TICKET": ["بلیتی نادروست", "تذكرة غير صالحة"],
  "Notifications": ["ئاگادارکردنەوەکان", "الإشعارات"],
  "Unsubscribed.": ["بەشداریکردن هەڵوەشایەوە.", "تم إلغاء الاشتراك."],
  "Publish score": ["ئەنجام بڵاو بکەرەوە", "نشر النتيجة"],
  "Find together": ["کورسیی تەنیشت یەک", "مقاعد متجاورة"],
  "Match center": ["ناوەندی یاری", "مركز المباراة"],
  "Fan Passport": ["پاسپۆرتی هاندەر", "جواز المشجع"],
  "PAST FIXTURE": ["یاریی پێشوو", "مباراة سابقة"],
  "Away fixture": ["یاریی دەرەوەی یاریگای خۆمان", "مباراة خارج الأرض"],
  "Choose seats": ["کورسی هەڵبژێرە", "اختر المقاعد"],
  "Save locally": ["لە ئامێرەکە پاشەکەوت بکە", "حفظ محلي"],
  "Your details": ["زانیارییەکانت", "بياناتك"],
  "Phone number": ["ژمارەی مۆبایل", "رقم الهاتف"],
  "VALID TICKET": ["بلیتی دروست", "تذكرة صالحة"],
  "ALREADY USED": ["پێشتر بەکارهاتووە", "مستخدمة سابقاً"],
  "Remove seat": ["لابردنی کورسی", "إزالة المقعد"],
  "Scan ticket": ["سکانی بلیت", "مسح التذكرة"],
  "Ticket code": ["کۆدی بلیت", "رمز التذكرة"],
  "Your ticket": ["بلیتەکەت", "تذكرتك"],
  "Kickoff in": ["ماوە بۆ دەستپێک", "الوقت المتبقي"],
  "Club inbox": ["پەیامەکانی یانە", "رسائل النادي"],
  "Live seats": ["کورسییەکان ڕاستەوخۆ", "تحديث مباشر للمقاعد"],
  "Local only": ["تەنها لەم ئامێرە", "محلي فقط"],
  "Reset view": ["گەڕاندنەوەی دیمەن", "إعادة ضبط العرض"],
  "Face pitch": ["ڕوو لە گۆڕەپان", "مواجهة الملعب"],
  "Enter your": ["بنووسە", "أدخل"],
  "First used": ["یەکەم بەکارهێنان", "أول استخدام"],
  "Match Day": ["ڕۆژی یاری", "يوم المباراة"],
  "MATCH DAY": ["ڕۆژی یاری", "يوم المباراة"],
  "Half-time": ["پشووی نێوان دوو نیوە", "استراحة الشوطين"],
  "Full-time": ["کۆتایی یاری", "نهاية المباراة"],
  "HALF-TIME": ["پشووی نێوان دوو نیوە", "استراحة الشوطين"],
  "FULL-TIME": ["کۆتایی یاری", "نهاية المباراة"],
  "Champions": ["پاڵەوانان", "الأبطال"],
  "Available": ["بەردەست", "متاح"],
  "Full name": ["ناوی تەواو", "الاسم الكامل"],
  "Scan next": ["سکانی دواتر", "مسح التالية"],
  "32′ Goal": ["٣٢′ گۆڵ", "٣٢′ هدف"],
  "admitted": ["هاتوونەتە ژوورەوە", "دخلوا"],
  "Selected": ["هەڵبژێردراو", "محدد"],
  "Continue": ["بەردەوام بە", "متابعة"],
  "UP NEXT": ["یاریی داهاتوو", "المباراة القادمة"],
  "Classic": ["کلاسیک", "كلاسيكي"],
  "Emerald": ["زومڕود", "زمردي"],
  "Revenue": ["داهات", "الإيرادات"],
  "Release": ["ئازادکردن", "تحرير"],
  "card ID": ["ناسنامەی کارت", "معرّف البطاقة"],
  "Tickets": ["بلیتەکان", "التذاكر"],
  "points": ["خاڵ", "نقطة"],
  "Booked": ["حجزکراو", "محجوز"],
  "number": ["ژمارە", "رقم"],
  "Review": ["پێداچوونەوە", "مراجعة"],
  "Entry": ["چوونەژوورەوە", "الدخول"],
  "PITCH": ["گۆڕەپانی یاری", "أرض الملعب"],
  "Total": ["کۆی گشتی", "المجموع"],
  "Seats": ["کورسییەکان", "المقاعد"],
  "seats": ["کورسی", "مقاعد"],
  "Close": ["داخستن", "إغلاق"],
  "Check": ["پشکنین", "تحقق"],
  "Price": ["نرخ", "السعر"],
  "VALID": ["دروستە", "صالحة"],
  "LIVE": ["ڕاستەوخۆ", "مباشر"],
  "Live": ["ڕاستەوخۆ", "مباشر"],
  "DEMO": ["تاقیکردنەوە", "تجريبي"],
  "demo": ["تاقیکردنەوە", "تجريبي"],
  "Zone": ["کەرت", "القطاع"],
  "Seat": ["کورسی", "المقعد"],
  "Home": ["خانەخوێ", "المضيف"],
  "Away": ["میوان", "الضيف"],
  "sold": ["فرۆشراو", "مباعة"],
  "Held": ["گیراوی کاتی", "محجوز مؤقتاً"],
  "seat": ["کورسی", "مقعد"],
  "Name": ["ناو", "الاسم"],
  "USED": ["بەکارهاتووە", "مستخدمة"],
  "Step": ["هەنگاو", "الخطوة"],
  "Row": ["ڕیز", "الصف"],
  "VS": ["بەرامبەر", "ضد"],
  "of": ["لە", "من"],
};
final _parts = RegExp(r'(?<![A-Za-z])(?:' +
    _labels.keys.map(RegExp.escape).join('|') +
    r')(?![A-Za-z])');
String local(BuildContext context, String text) {
  final lang = Provider.of<LocaleProvider?>(context, listen: false)?.language ??
      AppLanguage.english;
  if (lang == AppLanguage.english) return text;
  final col = lang == AppLanguage.kurdish ? 0 : 1;
  final exact = _labels[text];
  if (exact != null) return exact[col];
  if (text.startsWith('Kickoff in ')) {
    final v = RegExp(r'\d+').allMatches(text).map((x) => x.group(0)!).toList();
    if (v.length == 4)
      return "${_labels['Kickoff in']![col]}  ${v.first} ${col == 0 ? 'ڕۆژ' : 'يوم'}  ${v.skip(1).map((x) => x.padLeft(2, '0')).join(':')}";
  }
  final out = text
      .replaceAllMapped(_parts, (m) => _labels[m.group(0)]![col])
      .replaceAll(' v ', ' × ')
      .replaceAll(' vs ', ' × ');
  return Tr.text(lang, out);
}

class UpdateText extends StatelessWidget {
  const UpdateText(this.value,
      {super.key,
      this.style,
      this.textAlign,
      this.maxLines,
      this.overflow,
      this.softWrap});
  final String value;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider?>();
    return Text(local(context, value),
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap);
  }
}
