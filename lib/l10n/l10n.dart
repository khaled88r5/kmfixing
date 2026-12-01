import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Current app language. 'en' or 'ar'. Changing it rebuilds the whole app
/// (and flips the layout to right-to-left for Arabic).
final ValueNotifier<Locale> appLocale = ValueNotifier<Locale>(const Locale('en'));

const String _prefKey = 'app_language';

Future<void> loadAppLanguage() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'ar' || saved == 'en') {
      appLocale.value = Locale(saved!);
    } else {
      final sys = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      appLocale.value = Locale(sys == 'ar' ? 'ar' : 'en');
    }
  } catch (_) {}
}

Future<void> setAppLanguage(String code) async {
  appLocale.value = Locale(code);
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, code);
  } catch (_) {}
}

bool get isArabic => appLocale.value.languageCode == 'ar';

/// Translate an English UI string. Unknown strings stay English.
String t(String en) => isArabic ? (_ar[en] ?? en) : en;

const Map<String, String> _ar = {
  'Active': 'نشطة',
  'Active Trip': 'رحلة جارية',
  'Add': 'إضافة',
  'Add Manual Trip': 'إضافة رحلة يدويًا',
  'Add Test Trip': 'إضافة رحلة تجريبية',
  'Avg Speed': 'متوسط السرعة',
  'CURRENT VEHICLE': 'السيارة الحالية',
  'Cancel': 'إلغاء',
  'Car Maintenance Tracker': 'متابعة صيانة السيارة',
  'Car Make': 'الماركة',
  'Car Model': 'الموديل',
  'Continuing with existing trip.': 'تم استكمال الرحلة الحالية.',
  'Currency': 'العملة',
  'Current KM': 'الكيلومترات الحالية',
  'Current Kilometers': 'الكيلومترات الحالية',
  'DRIVE TIME': 'وقت القيادة',
  'Dashboard': 'الرئيسية',
  'Date reminder reset successfully': 'تم تصفير تذكير التاريخ',
  'Date-based Reminder': 'تذكير بالتاريخ',
  'Day(s)': 'يوم',
  'Delete': 'حذف',
  'Delete Maintenance Event': 'حذف الصيانة',
  'Delete Trip': 'حذف الرحلة',
  'Delete Vehicle': 'حذف السيارة',
  'Delete trip': 'حذف الرحلة',
  'Delete vehicle': 'حذف السيارة',
  'Dismiss': 'إغلاق',
  'Distance': 'المسافة',
  'Duration': 'المدة',
  'Egyptian pound (EGP)': 'الجنيه المصري (ج.م)',
  'End trip after stopping for': 'إنهاء الرحلة بعد التوقف لمدة',
  'Garage': 'الجراج',
  'Get Started': 'ابدأ الآن',
  'Initializing app...': 'جاري تشغيل التطبيق...',
  'KM Fixing': 'KM Fixing',
  'KM-based Reminder': 'تذكير بالكيلومترات',
  'KM/H': 'كم/س',
  'Kilometers (km)': 'كيلومتر (كم)',
  'LIVE': 'مباشر',
  'Last Maintenance': 'آخر صيانة',
  'Loading...': 'جاري التحميل...',
  'Maintenance': 'الصيانة',
  'Maintenance Reminders': 'تذكيرات الصيانة',
  'Maintenance Schedule': 'جدول الصيانة',
  'Maintenance kilometers reset successfully': 'تم تصفير كيلومترات الصيانة',
  'Maintenance reset successfully': 'تم تصفير الصيانة',
  'Make': 'الماركة',
  'Make (if not in list)': 'الماركة (لو مش في القائمة)',
  'Mark as done (reset km)': 'تم التنفيذ (تصفير الكيلومترات)',
  'Max Speed': 'أقصى سرعة',
  'Model': 'الموديل',
  'Model (if not in list)': 'الموديل (لو مش في القائمة)',
  'Month(s)': 'شهر',
  'Motion Detection Paused': 'اكتشاف الحركة متوقف مؤقتًا',
  'Next service due': 'الصيانة القادمة',
  'No km reminders yet. Add a service with a reminder to see it here.': 'لا توجد تذكيرات بعد. أضف صيانة بتذكير لتظهر هنا.',
  'No maintenance events recorded for this vehicle': 'لا توجد صيانات مسجلة لهذه السيارة',
  'No maintenance scheduled': 'لا توجد صيانة مجدولة',
  'No services yet. Tap + to add one.': 'لا توجد صيانات بعد. اضغط + للإضافة.',
  'No trips recorded for this vehicle': 'لا توجد رحلات مسجلة لهذه السيارة',
  'No trips recorded yet': 'لا توجد رحلات بعد',
  'No upcoming maintenance scheduled': 'لا توجد صيانة قادمة',
  'Nothing in this group': 'لا يوجد شيء في هذا القسم',
  'Quick Stats': 'إحصائيات سريعة',
  'Recent Activity': 'آخر النشاط',
  'Recent Maintenance': 'آخر الصيانات',
  'Recent Trips': 'آخر الرحلات',
  'Recent trips': 'آخر الرحلات',
  'Remind every': 'ذكّرني كل',
  'Remind every (km)': 'ذكّرني كل (كم)',
  'Reminders show when a service reaches its km interval or date. Set the interval when you add or edit a service.': 'التذكيرات بتظهر لما الصيانة توصل لعدد الكيلومترات أو التاريخ. حدد الفترة وإنت بتضيف الصيانة.',
  'Reset Date': 'تصفير التاريخ',
  'Reset KM': 'تصفير الكيلومترات',
  'Retry': 'إعادة المحاولة',
  'Service': 'الصيانة',
  'Service schedule': 'جدول الصيانة',
  'Settings': 'الإعدادات',
  'Sign out': 'تسجيل الخروج',
  'Skip for now': 'تخطي الآن',
  'Something went wrong': 'حصل خطأ',
  'Start tracking or add a manual trip': 'ابدأ التتبع أو أضف رحلة يدويًا',
  'Switch vehicle': 'تغيير السيارة',
  'THIS WEEK': 'هذا الأسبوع',
  'TRIPS': 'الرحلات',
  'Test GPS Location': 'اختبار موقع GPS',
  'Test Notification': 'اختبار الإشعار',
  'Total Distance': 'إجمالي المسافة',
  'Total Trips': 'إجمالي الرحلات',
  'Track every trip and never miss a service.': 'تابع كل رحلة ولا تفوّت أي صيانة.',
  'Track your vehicle maintenance and kilometers': 'تابع صيانة سيارتك وكيلومتراتها',
  'Trip tracking confirmed and continuing.': 'تم تأكيد الرحلة وجاري المتابعة.',
  'Trip tracking stopped and deleted': 'تم إيقاف الرحلة وحذفها',
  'Trips': 'الرحلات',
  'Unit': 'الوحدة',
  'Upcoming Maintenance': 'الصيانة القادمة',
  'Vehicles': 'السيارات',
  'View all': 'عرض الكل',
  'Wake lock disabled.': 'تم إيقاف إبقاء الشاشة شغالة.',
  'Wake lock enabled.': 'تم تشغيل إبقاء الشاشة شغالة.',
  'When the car stays stopped longer than this, the trip is saved. When you move again, a new trip starts automatically.': 'لو العربية وقفت أكتر من المدة دي، الرحلة بتتحفظ. ولما تتحرك تاني بتبدأ رحلة جديدة تلقائيًا.',
  'Year': 'السنة',
  'Year(s)': 'سنة',
  'Trips are recorded automatically': 'الرحلات بتتسجل تلقائيًا',
  'Service reminders by km, in EGP': 'تذكيرات الصيانة بالكيلومترات، بالجنيه',
  'Add your car to get started': 'أضف سيارتك للبدء',
  'Start trip': 'ابدأ الرحلة',
  'Stop trip': 'أنهِ الرحلة',
  'Overdue': 'متأخرة',
  'Due soon': 'قريبًا',
  'Healthy': 'سليمة',
  'All': 'الكل',
  'Distance ': 'المسافة ',
  'GPS & TRIP DETECTION': 'تحديد المواقع والرحلات',
  'UNITS & CURRENCY': 'الوحدات والعملة',
  'SERVICE REMINDERS': 'تذكيرات الصيانة',
  'LANGUAGE': 'اللغة',
  'Language': 'اللغة',
  'Auto-detect on. A trip starts when you move and ends when you stop.': 'الاكتشاف التلقائي شغال. الرحلة بتبدأ لما تتحرك وبتنتهي لما توقف.',
  'Select a vehicle to start monitoring': 'اختر سيارة لبدء المراقبة',
  'Delete vehicle?': 'حذف السيارة؟',
  'Recent': 'الأحدث',
  'Mark as done': 'تم التنفيذ',
  'km left': 'كم متبقي',
  'Odometer': 'العداد',
  'ODOMETER': 'العداد',
  'LAST SERVICE': 'آخر صيانة',
  'avg': 'متوسط',
  'max': 'أقصى',
  'No vehicle yet': 'لا توجد سيارة بعد',
};
