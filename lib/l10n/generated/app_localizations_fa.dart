// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get app_display_name => 'مایندفول';

  @override
  String get app_contributors => 'سازندگان';

  @override
  String get original_developer => 'سازندهٔ اصلی';

  @override
  String get persian_contributor => 'فارسی‌سازی و بهبود برنامه';

  @override
  String get copy_handle => 'کپی شناسه';

  @override
  String get handle_copied => 'شناسه کپی شد';

  @override
  String get startup_failed => 'مایندفول راه‌اندازی نشد. دوباره تلاش کنید.';

  @override
  String get retry_startup => 'تلاش دوباره';

  @override
  String get mindful_tagline => 'تمرکز بر آنچه واقعاً اهمیت دارد';

  @override
  String get unlock_button_label => 'باز کردن قفل';

  @override
  String get permission_status_off => 'خاموش';

  @override
  String get permission_status_allowed => 'مجاز';

  @override
  String get permission_status_not_allowed => 'غیرمجاز';

  @override
  String get permission_button_grant_permission => 'اعطای مجوز';

  @override
  String get permission_button_agree_and_continue => 'موافقم و ادامه';

  @override
  String get permission_button_not_now => 'فعلاً نه';

  @override
  String get permission_button_help => 'راهنمایی؟';

  @override
  String get permission_sheet_privacy_info =>
      'مایندفول ۱۰۰٪ امن است و کاملاً آفلاین کار می‌کند. هیچ‌گونه اطلاعات شخصی از شما جمع‌آوری یا ذخیره نمی‌شود.';

  @override
  String permission_grant_step_one(String button_label) {
    return '۱. روی دکمه «$button_label» بزنید.';
  }

  @override
  String get permission_grant_step_two =>
      '۲. در صفحه بعدی، مایندفول (Mindful) را انتخاب کنید.';

  @override
  String get permission_grant_step_three =>
      '۳. کلید مربوطه را مانند تصویر زیر روشن کنید.';

  @override
  String get permission_notification_title => 'ارسال اعلان‌ها';

  @override
  String get permission_alarms_title => 'زنگ‌ها و یادآورها';

  @override
  String get permission_alarms_info =>
      'لطفاً مجوز تنظیم زنگ‌ها و یادآورها را فعال کنید. با این مجوز، مایندفول می‌تواند زمان خواب شما را سر وقت آغاز کند و محدودیت‌های روزانه برنامه‌ها را رأس نیمه‌شب بازنشانی نماید.';

  @override
  String get permission_alarms_device_tile_label =>
      'اجازه تنظیم زنگ‌ها و یادآورها';

  @override
  String get permission_usage_title => 'دسترسی به آمار استفاده';

  @override
  String get permission_usage_info =>
      'لطفاً مجوز دسترسی به آمار استفاده را فعال کنید. این مجوز به مایندفول اجازه می‌دهد میزان استفاده شما از برنامه‌ها را پایش کرده و دسترسی به برنامه‌های انتخابی را مدیریت کند.';

  @override
  String get permission_usage_device_tile_label =>
      'اجازه دسترسی به آمار استفاده';

  @override
  String get permission_overlay_title => 'نمایش روی سایر برنامه‌ها';

  @override
  String get permission_overlay_info =>
      'لطفاً مجوز نمایش روی سایر برنامه‌ها را فعال کنید. به این ترتیب، هنگام باز کردن برنامه‌های مسدودشده، صفحه یادآوری مایندفول نمایش داده می‌شود تا تمرکزتان حفظ شود.';

  @override
  String get permission_overlay_device_tile_label =>
      'اجازه نمایش روی سایر برنامه‌ها';

  @override
  String get permission_accessibility_title => 'سرویس دسترسی‌پذیری';

  @override
  String get permission_accessibility_info =>
      'لطفاً مجوز دسترسی‌پذیری (Accessibility) را فعال کنید. این مجوز به مایندفول اجازه می‌دهد ویدیوهای کوتاه (مانند ریلز و شورتس) را در شبکه‌های اجتماعی و مرورگرها محدود کرده و وب‌سایت‌های نامناسب را مسدود کند.';

  @override
  String get permission_accessibility_required =>
      'مایندفول برای مسدودسازی مؤثر ویدیوهای کوتاه و وب‌سایت‌ها به مجوز دسترسی‌پذیری نیاز دارد.';

  @override
  String get permission_accessibility_device_tile_label => 'استفاده از Mindful';

  @override
  String get permission_dnd_title => 'حالت مزاحم نشوید';

  @override
  String get permission_dnd_info =>
      'لطفاً دسترسی حالت مزاحم نشوید را فعال کنید تا مایندفول بتواند هنگام زمان خواب یا جلسات تمرکز، این حالت را به‌طور خودکار مدیریت کند.';

  @override
  String get permission_dnd_tile_title => 'فعال‌سازی مزاحم نشوید';

  @override
  String get permission_dnd_tile_subtitle =>
      'حالت مزاحم نشوید (DND) هم‌زمان روشن شود.';

  @override
  String get permission_battery_optimization_tile_title =>
      'نادیده گرفتن بهینه‌سازی باتری';

  @override
  String get permission_battery_optimization_status_enabled =>
      'بدون محدودیت در پس‌زمینه';

  @override
  String get permission_battery_optimization_status_disabled =>
      'لغو محدودیت فعالیت پس‌زمینه';

  @override
  String get permission_battery_optimization_allow_info =>
      'فعال کردن «نادیده گرفتن بهینه‌سازی باتری» در برخی دستگاه‌ها به‌طور خودکار مجوز «زنگ‌ها و یادآورها» را نیز فعال می‌کند.';

  @override
  String get permission_vpn_title => 'ایجاد شبکه خصوصی محلی (VPN)';

  @override
  String get permission_vpn_info =>
      'لطفاً مجوز ایجاد اتصال VPN محلی را فعال کنید. مایندفول از یک VPN کاملاً داخلی و آفلاین روی دستگاه شما صرفاً برای قطع دسترسی اینترنت برنامه‌های انتخاب‌شده استفاده می‌کند.';

  @override
  String get permission_admin_title => 'دسترسی مدیر دستگاه';

  @override
  String get permission_admin_info =>
      'دسترسی مدیر دستگاه تنها برای عملکردهای ضروری و جلوگیری از حذف یا دست‌کاری ناخواسته محدودیت‌ها مورد نیاز است.';

  @override
  String get permission_admin_snack_alert =>
      'محافظت در برابر دست‌کاری فقط در بازه زمانی انتخاب‌شده قابل غیرفعال‌سازی است.';

  @override
  String get permission_notification_access_title => 'دسترسی به اعلان‌ها';

  @override
  String get permission_notification_access_info =>
      'لطفاً مجوز دسترسی به اعلان‌ها را فعال کنید تا مایندفول بتواند اعلان‌های شما را دسته‌بندی کرده و طبق زمان‌بندی دلخواهتان نمایش دهد.';

  @override
  String get permission_notification_access_required =>
      'مایندفول برای دسته‌بندی و زمان‌بندی اعلان‌ها به مجوز دسترسی به اعلان‌ها نیاز دارد.';

  @override
  String get permission_notification_access_device_tile_label =>
      'اجازه دسترسی به اعلان‌ها';

  @override
  String get day_today => 'امروز';

  @override
  String get day_yesterday => 'دیروز';

  @override
  String nDays(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString روز',
      one: '۱ روز',
      zero: '۰ روز',
    );
    return '$_temp0';
  }

  @override
  String nHours(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ساعت',
      one: '۱ ساعت',
      zero: '۰ ساعت',
    );
    return '$_temp0';
  }

  @override
  String nMinutes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString دقیقه',
      one: '۱ دقیقه',
      zero: '۰ دقیقه',
    );
    return '$_temp0';
  }

  @override
  String nSeconds(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ثانیه',
      one: '۱ ثانیه',
      zero: '۰ ثانیه',
    );
    return '$_temp0';
  }

  @override
  String get time_separator_and => 'و';

  @override
  String get timer_status_active => 'فعال';

  @override
  String get timer_status_paused => 'متوقف‌شده';

  @override
  String get create_button => 'ایجاد';

  @override
  String get update_button => 'به‌روزرسانی';

  @override
  String get dialog_button_cancel => 'انصراف';

  @override
  String get dialog_button_remove => 'حذف';

  @override
  String get dialog_button_set => 'تنظیم';

  @override
  String get dialog_button_reset => 'بازنشانی';

  @override
  String get dialog_button_infinite => 'نامحدود';

  @override
  String get schedule_start_label => 'شروع';

  @override
  String get schedule_end_label => 'پایان';

  @override
  String get exit_without_saving_dialog_info =>
      'آیا مطمئن هستید که می‌خواهید بدون ذخیره تغییرات خارج شوید؟';

  @override
  String get development_dialog_info =>
      'مایندفول همچنان در حال توسعه است و ممکن است شامل باگ یا قابلیت‌های ناتمام باشد. در صورت مشاهده هرگونه مشکل، لطفاً آن را گزارش دهید تا در بهبود برنامه به ما کمک کنید.\n\nسپاس از همراهی و بازخورد شما!';

  @override
  String get development_dialog_button_report_issue => 'گزارش مشکل';

  @override
  String get development_dialog_button_close => 'بستن';

  @override
  String get dnd_settings_tile_title => 'تنظیمات مزاحم نشوید';

  @override
  String get dnd_settings_tile_subtitle =>
      'مدیریت برنامه‌ها و اعلان‌های مجاز در حالت مزاحم نشوید.';

  @override
  String get quick_actions_heading => 'اقدامات سریع';

  @override
  String get select_distracting_apps_heading => 'انتخاب برنامه‌های حواس‌پرت‌کن';

  @override
  String get your_distracting_apps_heading => 'برنامه‌های حواس‌پرت‌کن شما';

  @override
  String get select_more_apps_heading => 'انتخاب برنامه‌های بیشتر';

  @override
  String get imp_distracting_apps_snack_alert =>
      'افزودن برنامه‌های حیاتی سیستم به فهرست برنامه‌های حواس‌پرت‌کن مجاز نیست.';

  @override
  String get custom_apps_quick_actions_unavailable_warning =>
      'آمار زمان صفحه و محدودیت‌ها برای این مورد در دسترس نیست. در حال حاضر فقط آمار مصرف اینترنت آن قابل مشاهده است.';

  @override
  String get create_group_fab_button => 'گروه جدید';

  @override
  String get active_period_info =>
      'بازه زمانی مجاز برای استفاده را مشخص کنید. خارج از این بازه، دسترسی به برنامه محدود خواهد شد.';

  @override
  String get minimum_distracting_apps_snack_alert =>
      'حداقل یک برنامه حواس‌پرت‌کن انتخاب کنید.';

  @override
  String get operation_failed_snack_alert => 'عملیات ناموفق بود، خطایی رخ داد!';

  @override
  String get app_restart_dialog_title => 'نیاز به راه‌اندازی مجدد';

  @override
  String get app_restart_dialog_info =>
      'مایندفول پس از پایان شمارش معکوس به‌طور خودکار دوباره راه‌اندازی می‌شود. لطفاً تا اعمال تغییرات شکیبا باشید.';

  @override
  String get accessibility_tip =>
      'مسدودسازی هوشمندانه‌تر و کم‌مصرف‌تر می‌خواهید؟ مجوز سرویس دسترسی‌پذیری را برای مایندفول فعال کنید.';

  @override
  String get battery_optimization_tip =>
      'مایندفول به‌درستی کار نمی‌کند؟ گزینه «نادیده گرفتن بهینه‌سازی باتری» را در تنظیمات فعال کنید تا در پس‌زمینه پایدار بماند.';

  @override
  String get invincible_mode_tip =>
      'نگران لغو ناخواسته محدودیت‌ها هستید؟ «حالت شکست‌ناپذیر» را فعال کنید تا محدودیت‌ها تا روز بعد یا بازه ویرایش قفل شوند.';

  @override
  String get glance_usage_tip =>
      'می‌خواهید دید سریعی داشته باشید؟ بخش «در یک نگاه» الگوی استفاده و زمان صفحه شما را خلاصه نشان می‌دهد.';

  @override
  String get tamper_protection_tip =>
      'قصد حذف مایندفول را دارید؟ ابتدا در «بازه مجاز حذف»، محافظت در برابر دست‌کاری را با خیال راحت غیرفعال کنید.';

  @override
  String get notification_blocking_tip =>
      'برای کاهش حواس‌پرتی، از بخش مسدودسازی اعلان‌ها برای بی‌صدا کردن برنامه‌های پرسرصدا استفاده کنید.';

  @override
  String get usage_history_tip =>
      'برای بررسی عادت‌های دیجیتال خود، سری به تاریخچه استفاده بزنید و روند روزهای گذشته را ببینید.';

  @override
  String get focus_mode_tip =>
      'نیاز به تمرکز عمیق دارید؟ «حالت تمرکز» را روشن کنید تا برنامه‌ها و اعلان‌ها حین کار مسدود شوند.';

  @override
  String get bedtime_reminder_tip =>
      'برای خواب آرام‌تر و باکیفیت‌تر، «حالت خواب» شبانه تنظیم کنید تا قبل از خواب از گوشی فاصله بگیرید.';

  @override
  String get custom_blocking_tip =>
      'تجربه‌ای متناسب با سبک زندگی خود می‌خواهید؟ قوانین مسدودسازی اختصاصی برای هر برنامه بسازید.';

  @override
  String get session_timeline_tip =>
      'می‌خواهید مسیر تمرکزتان را پیگیری کنید؟ جدول زمانی جلسات، پیشرفت روزبه‌روز شما را نشان می‌دهد.';

  @override
  String get short_content_blocking_tip =>
      'ویدیوهای کوتاه وقتتان را می‌گیرد؟ ریلز اینستاگرام، شورتس یوتیوب و موارد مشابه را محدود کنید.';

  @override
  String get parental_controls_tip =>
      'نیاز به کنترل والدین دارید؟ محدودیت‌های ایمن و قفل‌شده برای دستگاه فرزندتان تنظیم کنید.';

  @override
  String get notification_batching_tip =>
      'به‌جای حواس‌پرتی مداوم، اعلان‌ها را دسته‌بندی کنید تا همه را یک‌جا و در زمان مشخص بررسی کنید.';

  @override
  String get notification_scheduling_tip =>
      'برای برنامه‌های خاص زمان‌بندی تعیین کنید تا اعلان‌هایشان فقط در ساعات دلخواه شما برسند.';

  @override
  String get quick_focus_tile_tip =>
      'برای شروع فوری، کاشی سریع حالت تمرکز را به پنل تنظیمات سریع اندروید اضافه کنید.';

  @override
  String get app_shortcuts_tip =>
      'با نگه‌داشتن انگشت روی آیکون مایندفول، به میان‌برهای سریع برنامه دسترسی خواهید داشت.';

  @override
  String get backup_usage_db_tip =>
      'برای حفظ اطلاعاتتان، از پایگاه‌داده آمار استفاده نسخه پشتیبان تهیه کنید.';

  @override
  String get dynamic_material_color_tip =>
      'پوسته هماهنگ با تصویر زمینه می‌خواهید؟ «رنگ‌های پویا» را فعال کنید.';

  @override
  String get amoled_dark_theme_tip =>
      'برای صرفه‌جویی در باتری نمایشگرهای OLED، تم تاریک خالص AMOLED را فعال کنید.';

  @override
  String get customize_usage_history_tip =>
      'می‌توانید در تنظیمات مشخص کنید آمار استفاده تا چند هفته در دستگاه ذخیره بماند.';

  @override
  String get grouped_apps_blocking_tip =>
      'می‌خواهید چند برنامه را هم‌زمان محدود کنید؟ از «گروه‌های محدودیت» برای تعیین سقف زمانی مشترک استفاده کنید.';

  @override
  String get websites_blocking_tip =>
      'برای وب‌گردی امن‌تر و متمرکزتر، وب‌سایت‌های نامناسب یا دلخواهتان را مسدود کنید.';

  @override
  String get data_usage_tip =>
      'مصرف اینترنت همراه و وای‌فای هر برنامه را به‌دقت پایش و مدیریت کنید.';

  @override
  String get block_internet_tip =>
      'می‌خواهید اینترنت یک برنامه خاص را قطع کنید؟ از داشبورد همان برنامه دسترسی اینترنتش را ببندید.';

  @override
  String get emergency_passes_tip =>
      'کار ضروری پیش آمده؟ روزانه ۳ سهمیه «توقف اضطراری» ۵ دقیقه‌ای برای رفع موقت محدودیت دارید.';

  @override
  String get onboarding_skip_btn_label => 'رد کردن';

  @override
  String get onboarding_finish_setup_btn_label => 'پایان راه‌اندازی';

  @override
  String get onboarding_page_one_title => 'وقتِ تمرکز';

  @override
  String get onboarding_page_one_info =>
      'برنامه‌های حواس‌پرت‌کن را موقتاً ببندید و پخش ویدیوهای کوتاه را محدود کنید. برای کار یا مطالعه، یک بازهٔ تمرکز بسازید.';

  @override
  String get onboarding_page_two_title => 'برای روزتان حد بگذارید';

  @override
  String get onboarding_page_two_info =>
      'برای هر برنامه سقف استفادهٔ روزانه تعیین کنید. شب‌ها هم با فعال کردن حالت خواب، اعلان‌ها را کنار بگذارید.';

  @override
  String get onboarding_page_three_title => 'داده‌هایتان پیش خودتان می‌ماند';

  @override
  String get onboarding_page_three_info =>
      'مایندفول متن‌باز است و آفلاین کار می‌کند. برای دیدن آمار استفاده از گوشی، نیازی به حساب کاربری یا ارسال داده‌ها به سرور ندارید.';

  @override
  String get onboarding_page_permissions_title => 'دسترسی‌های برنامه';

  @override
  String get onboarding_page_permissions_info =>
      'برای نمایش آمار استفاده و اجرای محدودیت‌ها، دسترسی‌های لازم را فعال کنید. روی هر مورد بزنید تا دلیل و روش فعال‌سازی را ببینید.';

  @override
  String get dashboard_tab_title => 'داشبورد';

  @override
  String get focus_now_fab_button => 'شروع تمرکز';

  @override
  String get welcome_greetings => 'خوش برگشتی،';

  @override
  String get username_snack_alert =>
      'برای ویرایش نام کاربری، روی آن لمس طولانی کنید.';

  @override
  String get username_dialog_title => 'نام کاربری';

  @override
  String get username_dialog_info =>
      'نامی را وارد کنید که می‌خواهید در صفحه داشبورد نمایش داده شود.';

  @override
  String get username_dialog_button_apply => 'اعمال';

  @override
  String get glance_tile_title => 'در یک نگاه';

  @override
  String get glance_tile_subtitle => 'خلاصه سریع آمار استفاده شما.';

  @override
  String get parental_controls_tile_subtitle =>
      'حالت شکست‌ناپذیر و محافظت از دست‌کاری.';

  @override
  String get restrictions_heading => 'محدودیت‌ها';

  @override
  String get apps_blocking_tile_title => 'محدودسازی برنامه‌ها';

  @override
  String get apps_blocking_tile_subtitle =>
      'محدود کردن برنامه‌ها به روش‌های متنوع.';

  @override
  String get grouped_apps_blocking_tile_title => 'محدودسازی گروهی برنامه‌ها';

  @override
  String get grouped_apps_blocking_tile_subtitle =>
      'اعمال سقف زمانی مشترک برای چند برنامه.';

  @override
  String get shorts_blocking_tile_subtitle =>
      'محدود کردن ویدیوهای کوتاه در شبکه‌های اجتماعی.';

  @override
  String get websites_blocking_tile_subtitle =>
      'مسدودسازی وب‌سایت‌های بزرگسالان و دلخواه.';

  @override
  String get screen_time_label => 'زمان صفحه';

  @override
  String get total_data_label => 'کل مصرف داده';

  @override
  String get mobile_data_label => 'داده همراه';

  @override
  String get wifi_data_label => 'داده وای‌فای';

  @override
  String get focus_today_label => 'تمرکز امروز';

  @override
  String get focus_weekly_label => 'تمرکز هفتگی';

  @override
  String get focus_monthly_label => 'تمرکز ماهانه';

  @override
  String get focus_lifetime_label => 'مجموع تمرکز';

  @override
  String get longest_streak_label => 'بیشترین استمرار';

  @override
  String get current_streak_label => 'استمرار فعلی';

  @override
  String get successful_sessions_label => 'جلسات موفق';

  @override
  String get failed_sessions_label => 'جلسات ناموفق';

  @override
  String get statistics_tab_title => 'آمار';

  @override
  String get screen_segment_label => 'صفحه';

  @override
  String get data_segment_label => 'اینترنت';

  @override
  String get mobile_label => 'همراه';

  @override
  String get wifi_label => 'وای‌فای';

  @override
  String get most_used_apps_heading => 'پرمصرف‌ترین برنامه‌ها';

  @override
  String get show_all_apps_tile_title => 'نمایش همه برنامه‌ها';

  @override
  String get search_apps_hint => 'جست‌وجوی برنامه‌ها...';

  @override
  String get notifications_tab_title => 'اعلان‌ها';

  @override
  String get notifications_tab_info =>
      'اعلان‌های برنامه‌ها را دسته‌بندی کنید و زمان‌هایی مثل صبح، ظهر، عصر و شب تعیین نمایید تا بدون حواس‌پرتی مداوم از همه چیز باخبر بمانید.';

  @override
  String get batched_apps_tile_title => 'برنامه‌های دسته‌بندی‌شده';

  @override
  String get batch_recap_dropdown_title => 'نوع نمایش بسته اعلان‌ها';

  @override
  String get batch_recap_dropdown_info =>
      'انتخاب کنید هنگام رسیدن زمان ارسال، همه اعلان‌ها نمایش داده شوند یا فقط خلاصه آن‌ها.';

  @override
  String get batch_recap_option_summery_only => 'فقط خلاصه';

  @override
  String get batch_recap_option_all_notifications => 'همه اعلان‌ها';

  @override
  String get notification_history_tile_title => 'تاریخچه اعلان‌ها';

  @override
  String get store_all_tile_title => 'ذخیره همه اعلان‌ها';

  @override
  String get store_all_tile_subtitle =>
      'اعلان‌های خارج از دسته‌بندی هم ذخیره شوند.';

  @override
  String get schedules_heading => 'زمان‌بندی‌ها';

  @override
  String get new_schedule_fab_button => 'زمان‌بندی جدید';

  @override
  String get new_schedule_dialog_info =>
      'نامی برای این زمان‌بندی اعلان وارد کنید تا راحت‌تر آن را بشناسید.';

  @override
  String get new_schedule_dialog_field_label => 'نام زمان‌بندی';

  @override
  String get bedtime_tab_title => 'حالت خواب';

  @override
  String get bedtime_tab_info =>
      'ساعت و روزهای هفته را برای برنامه خواب خود تعیین کنید. برنامه‌های حواس‌پرت‌کن را مسدود کرده و حالت مزاحم نشوید را برای خوابی آرام فعال نمایید.';

  @override
  String get schedule_tile_title => 'زمان‌بندی';

  @override
  String get schedule_tile_subtitle =>
      'فعال یا غیرفعال کردن برنامه روزانه خواب.';

  @override
  String get bedtime_no_days_selected_snack_alert =>
      'حداقل یک روز از هفته را انتخاب کنید.';

  @override
  String get bedtime_minimum_duration_snack_alert =>
      'مدت کل زمان خواب باید حداقل ۳۰ دقیقه باشد.';

  @override
  String get distracting_apps_tile_title => 'برنامه‌های حواس‌پرت‌کن';

  @override
  String get distracting_apps_tile_subtitle =>
      'برنامه‌هایی که حواس شما را از خواب پرت می‌کنند انتخاب کنید.';

  @override
  String get bedtime_distracting_apps_modify_snack_alert =>
      'در حین فعال بودن برنامه خواب، تغییر فهرست برنامه‌های حواس‌پرت‌کن مجاز نیست.';

  @override
  String get parental_controls_tab_title => 'کنترل والدین';

  @override
  String get invincible_mode_heading => 'حالت شکست‌ناپذیر';

  @override
  String get invincible_mode_tile_title => 'فعال‌سازی حالت شکست‌ناپذیر';

  @override
  String get invincible_mode_info =>
      'با روشن بودن حالت شکست‌ناپذیر، پس از رسیدن به سقف مجاز روزانه دیگر امکان تغییر محدودیت‌های انتخابی را نخواهید داشت. تنها در «بازه ۱۰ دقیقه‌ای شکست‌ناپذیر» می‌توانید تنظیمات را ویرایش کنید.';

  @override
  String get invincible_mode_snack_alert =>
      'به‌دلیل فعال بودن حالت شکست‌ناپذیر، تغییر محدودیت‌ها مجاز نیست.';

  @override
  String get invincible_mode_dialog_info =>
      'آیا از فعال‌سازی حالت شکست‌ناپذیر کاملاً مطمئن هستید؟ این اقدام غیرقابل بازگشت است. پس از روشن کردن، تا زمانی که این برنامه روی دستگاه نصب است امکان خاموش کردن آن وجود ندارد.';

  @override
  String get invincible_mode_turn_off_snack_alert =>
      'تا زمانی که برنامه روی دستگاه نصب است، حالت شکست‌ناپذیر را نمی‌توان خاموش کرد.';

  @override
  String get invincible_mode_dialog_button_start_anyway => 'به‌هرحال فعال شود';

  @override
  String get invincible_mode_include_timer_tile_title => 'شامل محدودیت زمانی';

  @override
  String get invincible_mode_include_launch_limit_tile_title =>
      'شامل سقف دفعات اجرا';

  @override
  String get invincible_mode_include_active_period_tile_title =>
      'شامل بازه زمانی مجاز';

  @override
  String get invincible_mode_app_restrictions_tile_title =>
      'محدودیت‌های برنامه';

  @override
  String get invincible_mode_app_restrictions_tile_subtitle =>
      'جلوگیری از تغییر محدودیت‌های انتخابی برنامه پس از پایان سهمیه روزانه.';

  @override
  String get invincible_mode_group_restrictions_tile_title =>
      'محدودیت‌های گروهی';

  @override
  String get invincible_mode_group_restrictions_tile_subtitle =>
      'جلوگیری از تغییر محدودیت‌های گروه پس از پایان سهمیه روزانه.';

  @override
  String get invincible_mode_include_shorts_timer_tile_title =>
      'شامل محدودیت ویدیوهای کوتاه';

  @override
  String get invincible_mode_include_shorts_timer_tile_subtitle =>
      'جلوگیری از تغییر پس از رسیدن به سقف روزانه ویدیوهای کوتاه.';

  @override
  String get invincible_mode_include_bedtime_tile_title => 'شامل حالت خواب';

  @override
  String get invincible_mode_include_bedtime_tile_subtitle =>
      'جلوگیری از ایجاد تغییر در طول زمان فعال بودن برنامه خواب.';

  @override
  String get protected_access_tile_title => 'ورود محافظت‌شده';

  @override
  String get protected_access_tile_subtitle =>
      'محافظت از مایندفول با قفل صفحه دستگاه.';

  @override
  String get protected_access_no_lock_snack_alert =>
      'برای فعال‌سازی این قابلیت، ابتدا یک قفل بیومتریک (اثر انگشت یا رمز) روی گوشی تنظیم کنید.';

  @override
  String get protected_access_removed_lock_snack_alert =>
      'قفل دستگاه شما حذف شده است. برای ادامه لطفاً قفل جدیدی تنظیم کنید.';

  @override
  String get protected_access_failed_lock_snack_alert =>
      'احراز هویت ناموفق بود. برای ادامه باید قفل دستگاه را تأیید کنید.';

  @override
  String get tamper_protection_tile_title => 'محافظت در برابر دست‌کاری';

  @override
  String get tamper_protection_tile_subtitle =>
      'جلوگیری از حذف یا توقف اجباری برنامه.';

  @override
  String get tamper_protection_confirmation_dialog_info =>
      'پس از فعال‌سازی، به هیچ وجه قادر به حذف، توقف اجباری یا پاک کردن داده‌های مایندفول نخواهید بود — مگر در «بازه مجاز حذف» که خودتان تعیین کرده‌اید. هیچ راه میان‌بری وجود ندارد.\n\nبا آگاهی کامل ادامه دهید.';

  @override
  String get uninstall_window_tile_title => 'بازه مجاز حذف';

  @override
  String get uninstall_window_tile_subtitle =>
      'محافظت در برابر دست‌کاری تا ۱۰ دقیقه پس از ساعت انتخاب‌شده قابل غیرفعال‌سازی است.';

  @override
  String get invincible_window_tile_title => 'بازه مجاز ویرایش';

  @override
  String get invincible_window_tile_subtitle =>
      'محدودیت‌های انتخابی تا ۱۰ دقیقه پس از ساعت تعیین‌شده قابل ویرایش هستند.';

  @override
  String get shorts_blocking_tab_title => 'ویدیوهای کوتاه';

  @override
  String get shorts_blocking_tab_info =>
      'مدت زمانی را که در ویدیوهای کوتاه شبکه‌هایی مانند اینستاگرام، یوتیوب، اسنپ‌چت و فیسبوک (از جمله نسخه وب آن‌ها) می‌گذرانید کنترل کنید.';

  @override
  String get short_content_heading => 'محتوای کوتاه';

  @override
  String shorts_time_left_from(String timeShortString) {
    return 'باقی‌مانده از $timeShortString';
  }

  @override
  String get short_content_timer_picker_dialog_info =>
      'یک سقف زمانی روزانه برای ویدیوهای کوتاه تعیین کنید. پس از پایان سهمیه، دسترسی به ویدیوهای کوتاه تا نیمه‌شب متوقف می‌شود.';

  @override
  String get instagram_features_tile_title => 'اینستاگرام';

  @override
  String get instagram_features_tile_subtitle =>
      'محدودسازی بخش‌های اینستاگرام.';

  @override
  String get instagram_features_block_reels => 'محدود کردن بخش ریلز (Reels).';

  @override
  String get instagram_features_block_explore =>
      'محدود کردن بخش اکسپلور (Explore).';

  @override
  String get snapchat_features_tile_title => 'اسنپ‌چت';

  @override
  String get snapchat_features_tile_subtitle => 'محدودسازی بخش‌های اسنپ‌چت.';

  @override
  String get snapchat_features_block_spotlight =>
      'محدود کردن بخش اسپات‌لایت (Spotlight).';

  @override
  String get snapchat_features_block_discover =>
      'محدود کردن بخش دیسکاور (Discover).';

  @override
  String get youtube_features_tile_title => 'یوتیوب';

  @override
  String get youtube_features_tile_subtitle =>
      'محدود کردن بخش شورتس (Shorts) یوتیوب.';

  @override
  String get facebook_features_tile_title => 'فیسبوک';

  @override
  String get facebook_features_tile_subtitle =>
      'محدود کردن بخش ریلز (Reels) فیسبوک.';

  @override
  String get reddit_features_tile_title => 'ردیت';

  @override
  String get reddit_features_tile_subtitle => 'محدود کردن ویدیوهای کوتاه ردیت.';

  @override
  String get websites_blocking_tab_title => 'مسدودسازی وب‌سایت‌ها';

  @override
  String get websites_blocking_tab_info =>
      'وب‌سایت‌های غیراخلاقی و هر سایت دلخواه دیگری را مسدود کنید تا تجربه‌ای امن‌تر و متمرکزتر در وب داشته باشید.';

  @override
  String get adult_content_heading => 'محتوای بزرگسالان';

  @override
  String get block_nsfw_title => 'مسدودسازی محتوای غیراخلاقی';

  @override
  String get block_nsfw_subtitle =>
      'جلوگیری از باز شدن وب‌سایت‌های بزرگسالان در مرورگرها.';

  @override
  String get block_nsfw_dialog_info =>
      'آیا مطمئن هستید؟ این اقدام غیرقابل بازگشت است. پس از روشن کردن مسدودکننده سایت‌های بزرگسالان، تا زمانی که برنامه روی دستگاه نصب است امکان خاموش کردن آن وجود ندارد.';

  @override
  String get block_nsfw_dialog_button_block_anyway => 'به‌هرحال مسدود شود';

  @override
  String get blocked_websites_heading => 'وب‌سایت‌های مسدودشده';

  @override
  String get blocked_websites_empty_list_hint =>
      'برای افزودن وب‌سایت‌های حواس‌پرت‌کن به فهرست مسدودی‌ها، روی دکمه «+ افزودن وب‌سایت» بزنید.';

  @override
  String get add_website_fab_button => 'افزودن وب‌سایت';

  @override
  String get add_website_dialog_title => 'وب‌سایت حواس‌پرت‌کن';

  @override
  String get add_website_dialog_info =>
      'نشانی (URL) وب‌سایتی را که می‌خواهید مسدود شود وارد کنید.';

  @override
  String get add_website_dialog_is_nsfw => 'آیا سایت غیراخلاقی (NSFW) است؟';

  @override
  String get add_website_dialog_nsfw_warning =>
      'هشدار: سایت‌های غیراخلاقی پس از افزوده شدن دیگر قابل حذف نیستند.';

  @override
  String get add_website_dialog_button_block => 'مسدود کردن';

  @override
  String get add_website_already_exist_snack_alert =>
      'این نشانی از قبل در فهرست وب‌سایت‌های مسدودشده وجود دارد.';

  @override
  String get add_website_invalid_url_snack_alert =>
      'نشانی نامعتبر است! امکان تشخیص دامنه سایت وجود ندارد.';

  @override
  String get remove_website_dialog_title => 'حذف وب‌سایت';

  @override
  String remove_website_dialog_info(String websitehost) {
    return 'آیا مطمئن هستید که می‌خواهید «$websitehost» را از فهرست وب‌سایت‌های مسدودشده حذف کنید؟';
  }

  @override
  String get focus_tab_title => 'تمرکز';

  @override
  String get focus_tab_info =>
      'هر زمان به تمرکز عمیق نیاز دارید، یک جلسه جدید بسازید؛ نوع فعالیت و برنامه‌های حواس‌پرت‌کن را انتخاب کنید و حالت مزاحم نشوید را روشن نمایید.';

  @override
  String get active_session_card_title => 'جلسه فعال';

  @override
  String get active_session_card_info =>
      'یک جلسه تمرکز در حال اجراست! برای مشاهده پیشرفت و زمان سپری‌شده، روی «مشاهده» بزنید.';

  @override
  String get active_session_card_view_button => 'مشاهده';

  @override
  String get focus_distracting_apps_removal_snack_alert =>
      'حذف برنامه از فهرست حواس‌پرت‌کن‌ها هنگام فعال بودن جلسه تمرکز مجاز نیست؛ اما همچنان می‌توانید برنامه‌های جدیدی به آن اضافه کنید.';

  @override
  String get focus_profile_tile_title => 'پروفایل تمرکز';

  @override
  String get focus_session_duration_tile_title => 'مدت جلسه';

  @override
  String get focus_session_duration_tile_subtitle =>
      'نامحدود (تا زمانی که متوقف کنید)';

  @override
  String get focus_session_duration_dialog_info =>
      'مدت زمان دلخواه خود را برای این جلسه تمرکز انتخاب کنید تا بدانید چه مدت می‌خواهید بدون حواس‌پرتی متمرکز بمانید.';

  @override
  String get focus_profile_customization_tile_title => 'سفارشی‌سازی پروفایل';

  @override
  String get focus_profile_customization_tile_subtitle =>
      'تنظیمات اختصاصی پروفایل انتخاب‌شده را ویرایش کنید.';

  @override
  String get focus_enforce_tile_title => 'قفل اجباری جلسه';

  @override
  String get focus_enforce_tile_subtitle =>
      'جلوگیری از پایان دادن به جلسه پیش از اتمام زمان.';

  @override
  String get focus_session_start_button => 'برای شروع جلسه بکشید';

  @override
  String get focus_session_minimum_apps_snack_alert =>
      'برای شروع جلسه تمرکز، حداقل یک برنامه حواس‌پرت‌کن انتخاب کنید.';

  @override
  String get focus_session_already_active_snack_alert =>
      'در حال حاضر یک جلسه تمرکز فعال دارید. پیش از شروع جلسه جدید، ابتدا جلسه فعلی را به پایان برسانید.';

  @override
  String get focus_session_type_study => 'مطالعه';

  @override
  String get focus_session_type_work => 'کار';

  @override
  String get focus_session_type_exercise => 'ورزش';

  @override
  String get focus_session_type_meditation => 'مدیتیشن';

  @override
  String get focus_session_type_creativeWriting => 'نویسندگی خلاق';

  @override
  String get focus_session_type_reading => 'کتاب‌خوانی';

  @override
  String get focus_session_type_programming => 'برنامه‌نویسی';

  @override
  String get focus_session_type_chores => 'کارهای روزمره';

  @override
  String get focus_session_type_projectPlanning => 'برنامه‌ریزی پروژه';

  @override
  String get focus_session_type_artAndDesign => 'هنر و طراحی';

  @override
  String get focus_session_type_languageLearning => 'یادگیری زبان';

  @override
  String get focus_session_type_musicPractice => 'تمرین موسیقی';

  @override
  String get focus_session_type_selfCare => 'مراقبت از خود';

  @override
  String get focus_session_type_brainstorming => 'طوفان فکری';

  @override
  String get focus_session_type_skillDevelopment => 'توسعه مهارت';

  @override
  String get focus_session_type_research => 'پژوهش';

  @override
  String get focus_session_type_networking => 'شبکه‌سازی';

  @override
  String get focus_session_type_cooking => 'آشپزی';

  @override
  String get focus_session_type_sportsTraining => 'تمرین ورزشی';

  @override
  String get focus_session_type_restAndRelaxation => 'استراحت و آرامش';

  @override
  String get focus_session_type_other => 'سایر';

  @override
  String get timeline_tab_title => 'جدول زمانی';

  @override
  String get focus_timeline_tab_info =>
      'با انتخاب هر تاریخ از تقویم، مسیر تمرکز خود را مرور کنید؛ پیشرفتتان را بسنجید، موفقیت‌ها را ببینید و از چالش‌ها بیاموزید.';

  @override
  String selected_month_productive_time_snack_alert(String timeString) {
    return 'مجموع زمان مفید شما در ماه انتخاب‌شده $timeString بوده است.';
  }

  @override
  String get selected_month_productive_days_label => 'روزهای پربازده';

  @override
  String selected_month_productive_days_snack_alert(num daysCount) {
    return 'در ماه انتخاب‌شده در مجموع $daysCount روز پربازده داشته‌اید.';
  }

  @override
  String get selected_day_focused_time_label => 'زمان تمرکز';

  @override
  String selected_day_focused_time_snack_alert(String timeString) {
    return 'مجموع زمان تمرکز شما در روز انتخاب‌شده $timeString بوده است.';
  }

  @override
  String get calender_heading => 'تقویم';

  @override
  String get your_sessions_heading => 'جلسات شما';

  @override
  String get your_sessions_empty_list_hint =>
      'هیچ جلسه تمرکزی برای روز انتخاب‌شده ثبت نشده است.';

  @override
  String get focus_session_tile_timestamp_label => 'زمان ثبت';

  @override
  String get focus_session_tile_duration_label => 'مدت زمان';

  @override
  String get focus_session_tile_reflection_label => 'یادداشت بازبینی';

  @override
  String get focus_session_state_active => 'در حال اجرا';

  @override
  String get focus_session_state_successful => 'موفق';

  @override
  String get focus_session_state_failed => 'ناموفق';

  @override
  String get active_session_tab_title => 'جلسه فعال';

  @override
  String get active_session_none_warning =>
      'جلسه فعالی یافت نشد. بازگشت به صفحه اصلی.';

  @override
  String get active_session_dialog_button_keep_pushing => 'ادامه می‌دهم';

  @override
  String get active_session_finish_dialog_title => 'پایان جلسه';

  @override
  String get active_session_finish_dialog_info =>
      'قوی بمانید! در حال ساختن تمرکزی ارزشمند هستید. آیا مطمئن هستید که می‌خواهید این جلسه را به پایان برسانید؟ هر لحظه اضافه شما را به هدفتان نزدیک‌تر می‌کند.';

  @override
  String get active_session_giveup_dialog_title => 'انصراف از جلسه';

  @override
  String get active_session_giveup_dialog_info =>
      'صبر کنید! خیلی نزدیک هستید، الان تسلیم نشوید! آیا مطمئن هستید که می‌خواهید جلسه را زودتر متوقف کنید؟ پیشرفت این جلسه از دست می‌رود.';

  @override
  String get active_session_reflection_dialog_title => 'بازبینی جلسه';

  @override
  String get active_session_reflection_dialog_info =>
      'لحظه‌ای به پیشرفت خود فکر کنید. هدفتان از این جلسه چه بود و چه دستاوردی داشتید؟';

  @override
  String get active_session_reflection_dialog_tip =>
      'نکته: همیشه می‌توانید این یادداشت را بعداً در جدول زمانی جلسات ویرایش کنید.';

  @override
  String get active_session_giveup_snack_alert =>
      'این بار تسلیم شدید؛ اما نگران نباشید! دفعه بعد قوی‌تر برمی‌گردید — هر تلاشی ارزشمند است.';

  @override
  String get active_session_quote_one =>
      'هر قدم مهم است؛ قوی بمانید و ادامه دهید';

  @override
  String get active_session_quote_two =>
      'متمرکز بمانید! پیشرفت فوق‌العاده‌ای دارید';

  @override
  String get active_session_quote_three =>
      'عالی پیش می‌روید! همین ریتم را حفظ کنید';

  @override
  String get active_session_quote_four =>
      'چیز زیادی نمانده، عملکردتان بی‌نظیر است';

  @override
  String active_session_quote_five(String durationString) {
    return 'تبریک 🎉\nجلسه تمرکز $durationString خود را با موفقیت به پایان رساندید.\n\nدمتون گرم، همین مسیر درخشان را ادامه دهید!';
  }

  @override
  String get restriction_groups_tab_title => 'گروه‌های محدودیت';

  @override
  String get restriction_groups_tab_info =>
      'برای گروهی از برنامه‌ها یک سقف زمانی مشترک تعیین کنید. به‌محض رسیدن مجموع مصرف به این سقف، همه برنامه‌های گروه برای حفظ تمرکز شما متوقف می‌شوند.';

  @override
  String get restriction_group_time_spent_label => 'مصرف امروز';

  @override
  String get restriction_group_time_left_label => 'باقی‌مانده امروز';

  @override
  String get restriction_group_name_tile_title => 'نام گروه';

  @override
  String get restriction_group_name_picker_dialog_info =>
      'نامی برای گروه محدودیت وارد کنید تا مدیریت آن ساده‌تر شود.';

  @override
  String get restriction_group_timer_tile_title => 'محدودیت زمانی گروه';

  @override
  String get restriction_group_timer_picker_dialog_info =>
      'یک سقف زمانی روزانه برای این گروه تعیین کنید. با رسیدن به این سقف، همه برنامه‌های عضو گروه تا نیمه‌شب متوقف می‌شوند.';

  @override
  String get restriction_group_active_period_tile_title => 'بازه مجاز گروه';

  @override
  String get remove_restriction_group_dialog_title => 'حذف گروه';

  @override
  String remove_restriction_group_dialog_info(String groupName) {
    return 'آیا مطمئن هستید که می‌خواهید گروه «$groupName» را از گروه‌های محدودیت حذف کنید؟';
  }

  @override
  String get restriction_group_invalid_limits_snack_alert =>
      'حداقل یک محدودیت زمانی یا بازه زمانی مجاز تنظیم کنید.';

  @override
  String get notifications_empty_list_hint =>
      'امروز هیچ اعلانی دسته‌بندی نشده است.';

  @override
  String get conversations_label => 'گفت‌وگوها';

  @override
  String get last_24_hours_heading => '۲۴ ساعت گذشته';

  @override
  String get notification_timeline_tab_info =>
      'با انتخاب تاریخ از تقویم، تاریخچه اعلان‌هایتان را مرور کنید و ببینید کدام برنامه‌ها بیشترین توجه شما را جلب کرده‌اند.';

  @override
  String get monthly_label => 'ماهانه';

  @override
  String get daily_label => 'روزانه';

  @override
  String get search_notifications_sheet_info =>
      'اعلان‌های قبلی را با جست‌وجو در عنوان یا متن آن‌ها به‌سادگی پیدا کنید.';

  @override
  String get search_notifications_hint => 'جست‌وجوی اعلان‌ها...';

  @override
  String get search_notifications_empty_list_hint =>
      'هیچ اعلانی مطابق با جست‌وجوی شما یافت نشد.';

  @override
  String get app_info_none_warning =>
      'برنامه‌ای با این شناسه یافت نشد. بازگشت به صفحه اصلی.';

  @override
  String get emergency_fab_button => 'اضطراری';

  @override
  String emergency_dialog_info(num leftPassesCount) {
    return 'این اقدام مسدودکننده برنامه‌ها را به مدت ۵ دقیقه متوقف می‌کند. شما $leftPassesCount سهمیه باقی‌مانده دارید. پس از اتمام سهمیه‌ها، برنامه تا نیمه‌شب یا پایان جلسه تمرکز مسدود می‌ماند.\n\nآیا می‌خواهید ادامه دهید؟';
  }

  @override
  String get emergency_dialog_button_use_anyway => 'استفاده از سهمیه';

  @override
  String get emergency_started_snack_alert =>
      'مسدودکننده برنامه‌ها متوقف شد و پس از ۵ دقیقه دوباره فعال می‌شود.';

  @override
  String get emergency_already_active_snack_alert =>
      'مسدودکننده برنامه‌ها در حال حاضر متوقف یا غیرفعال است. در صورت روشن بودن اعلان‌ها، زمان باقی‌مانده به شما اطلاع داده می‌شود.';

  @override
  String get emergency_no_pass_left_snack_alert =>
      'تمام سهمیه‌های اضطراری امروز را مصرف کرده‌اید. برنامه‌های مسدودشده تا نیمه‌شب یا پایان جلسه تمرکز بسته می‌مانند.';

  @override
  String get app_limit_status_not_set => 'تنظیم‌نشده';

  @override
  String get app_timer_tile_title => 'محدودیت زمانی';

  @override
  String get app_timer_picker_dialog_info =>
      'یک سقف زمانی روزانه برای این برنامه تعیین کنید. با رسیدن به این سقف، برنامه تا نیمه‌شب متوقف می‌شود.';

  @override
  String get usage_reminders_tile_title => 'یادآور مصرف';

  @override
  String get usage_reminders_tile_subtitle =>
      'تلنگرهای ملایم حین استفاده از برنامه‌های زمان‌دار.';

  @override
  String get app_launch_limit_tile_title => 'سقف دفعات باز کردن';

  @override
  String app_launch_limit_tile_subtitle(num count) {
    return 'امروز $count بار باز شده است.';
  }

  @override
  String get app_launch_limit_picker_dialog_info =>
      'تعیین کنید روزانه چند بار اجازه باز کردن این برنامه را دارید. پس از رسیدن به سقف، برنامه تا نیمه‌شب متوقف می‌شود.';

  @override
  String get app_active_period_tile_title => 'بازه زمانی مجاز';

  @override
  String app_active_period_tile_subtitle(String startTime, String endTime) {
    return 'از $startTime تا $endTime';
  }

  @override
  String get internet_access_tile_title => 'دسترسی اینترنت';

  @override
  String get internet_access_tile_subtitle =>
      'برای قطع اینترنت این برنامه خاموش کنید.';

  @override
  String internet_access_blocked_snack_alert(String appName) {
    return 'دسترسی اینترنت «$appName» مسدود شد.';
  }

  @override
  String internet_access_unblocked_snack_alert(String appName) {
    return 'دسترسی اینترنت «$appName» مجدداً برقرار شد.';
  }

  @override
  String get launch_app_tile_title => 'اجرای برنامه';

  @override
  String launch_app_tile_subtitle(String appName) {
    return 'باز کردن $appName.';
  }

  @override
  String get go_to_app_settings_tile_title => 'تنظیمات سیستمی برنامه';

  @override
  String get go_to_app_settings_tile_subtitle =>
      'مدیریت اعلان‌ها، مجوزها، حافظه و سایر تنظیمات اندروید.';

  @override
  String get include_in_stats_tile_title => 'محاسبه در آمار صفحه';

  @override
  String get include_in_stats_tile_subtitle =>
      'برای حذف این برنامه از کل زمان صفحه خاموش کنید.';

  @override
  String app_excluded_from_stats_snack_alert(String appName) {
    return '«$appName» از محاسبه کل زمان صفحه حذف شد.';
  }

  @override
  String app_include_to_stats_snack_alert(String appName) {
    return '«$appName» به محاسبه کل زمان صفحه اضافه شد.';
  }

  @override
  String get general_tab_title => 'عمومی';

  @override
  String get appearance_heading => 'ظاهر و پوسته';

  @override
  String get theme_mode_tile_title => 'حالت پوسته';

  @override
  String get theme_mode_system_label => 'مطابق سیستم';

  @override
  String get theme_mode_light_label => 'روشن';

  @override
  String get theme_mode_dark_label => 'تیره';

  @override
  String get material_color_tile_title => 'رنگ تم';

  @override
  String get amoled_dark_tile_title => 'تیره خالص AMOLED';

  @override
  String get amoled_dark_tile_subtitle =>
      'استفاده از رنگ مشکی خالص در حالت تیره.';

  @override
  String get dynamic_colors_tile_title => 'رنگ‌های پویا';

  @override
  String get dynamic_colors_tile_subtitle =>
      'هماهنگی رنگ‌ها با تصویر زمینه دستگاه (در صورت پشتیبانی).';

  @override
  String get defaults_heading => 'پیش‌فرض‌ها';

  @override
  String get app_language_tile_title => 'زبان برنامه';

  @override
  String get default_home_tab_tile_title => 'تب پیش‌فرض خانه';

  @override
  String get usage_history_tile_title => 'مدت نگهداری تاریخچه';

  @override
  String get usage_history_15_days => '۱۵ روز';

  @override
  String get usage_history_1_month => '۱ ماه';

  @override
  String get usage_history_3_month => '۳ ماه';

  @override
  String get usage_history_6_month => '۶ ماه';

  @override
  String get usage_history_1_year => '۱ سال';

  @override
  String get service_heading => 'سرویس پس‌زمینه';

  @override
  String get service_stopping_warning =>
      'اگر مایندفول به‌طور ناگهانی متوقف می‌شود، مجوز «نادیده گرفتن بهینه‌سازی باتری» را فعال کنید تا در پس‌زمینه پایدار بماند. در صورت ادامه مشکل، مایندفول را در فهرست سفید (شروع خودکار) گوشی قرار دهید.';

  @override
  String get whitelist_app_tile_title => 'افزودن به فهرست سفید';

  @override
  String get whitelist_app_tile_subtitle =>
      'اجازه شروع خودکار مایندفول در پس‌زمینه.';

  @override
  String get whitelist_app_unsupported_snack_alert =>
      'این دستگاه از مدیریت شروع خودکار پشتیبانی نمی‌کند.';

  @override
  String get database_tab_title => 'پایگاه‌داده';

  @override
  String get import_db_tile_title => 'درون‌ریزی پایگاه‌داده';

  @override
  String get import_db_tile_subtitle => 'بازیابی پایگاه‌داده از فایل پشتیبان.';

  @override
  String get export_db_tile_title => 'برون‌ریزی پایگاه‌داده';

  @override
  String get export_db_tile_subtitle =>
      'ذخیره نسخه پشتیبان پایگاه‌داده در فایل.';

  @override
  String get crash_logs_heading => 'گزارش خطاها';

  @override
  String get crash_logs_info =>
      'در صورت بروز خطا، می‌توانید فایل گزارش را در گیت‌هاب ارسال کنید. این فایل شامل مشخصاتی مانند سازنده و مدل گوشی، نسخه اندروید، نسخه SDK و جزئیات خطاهاست و به رفع سریع‌تر مشکل کمک می‌کند.';

  @override
  String get crash_logs_export_tile_title => 'خروجی گزارش خطاها';

  @override
  String get crash_logs_export_tile_subtitle =>
      'ذخیره گزارش خطاها در قالب فایل JSON.';

  @override
  String get crash_logs_view_tile_title => 'مشاهده گزارش‌ها';

  @override
  String get crash_logs_view_tile_subtitle => 'بررسی گزارش خطاهای ذخیره‌شده.';

  @override
  String get crash_logs_empty_list_hint => 'تاکنون هیچ خطایی ثبت نشده است.';

  @override
  String get crash_logs_clear_tile_title => 'پاک‌سازی گزارش‌ها';

  @override
  String get crash_logs_clear_tile_subtitle =>
      'حذف تمام گزارش خطاها از پایگاه‌داده.';

  @override
  String get crash_logs_clear_dialog_info =>
      'آیا مطمئن هستید که می‌خواهید تمام گزارش خطاها را از پایگاه‌داده پاک کنید؟';

  @override
  String get crash_logs_clear_dialog_button_clear_anyway => 'به‌هرحال پاک شود';

  @override
  String get about_tab_title => 'درباره';

  @override
  String get changelog_tile_title => 'تغییرات نسخه';

  @override
  String get changelog_tile_subtitle => 'آشنایی با ویژگی‌های جدید.';

  @override
  String get full_changelog_tile_title => 'فهرست کامل تغییرات';

  @override
  String get redirected_to_github_subtitle => 'به گیت‌هاب هدایت خواهید شد.';

  @override
  String get contribute_heading => 'مشارکت و پشتیبانی';

  @override
  String get github_tile_title => 'گیت‌هاب';

  @override
  String get github_tile_subtitle => 'مشاهده کد منبع برنامه.';

  @override
  String get report_issue_tile_title => 'گزارش باگ یا مشکل';

  @override
  String get suggest_idea_tile_title => 'پیشنهاد قابلیت جدید';

  @override
  String get write_email_tile_title => 'ارسال ایمیل به ما';

  @override
  String get write_email_tile_subtitle => 'به برنامه ایمیل هدایت خواهید شد.';

  @override
  String get privacy_policy_heading => 'سیاست حریم خصوصی';

  @override
  String get privacy_policy_info =>
      'مایندفول متعهد به حفاظت از حریم خصوصی شماست. ما هیچ‌گونه داده کاربری جمع‌آوری، ذخیره یا منتقل نمی‌کنیم. این برنامه کاملاً آفلاین کار می‌کند و نیازی به اتصال اینترنت ندارد تا اطلاعات شخصی شما در امنیت کامل روی دستگاه خودتان باقی بماند. به عنوان یک نرم‌افزار آزاد و متن‌باز (FOSS)، مایندفول شفافیت کامل و کنترل تام کاربر بر داده‌هایش را تضمین می‌کند.';

  @override
  String get more_details_button => 'جزئیات بیشتر';

  @override
  String get dashboard_productivity => 'بهره‌وری';

  @override
  String get dashboard_habits => 'عادت‌ها';

  @override
  String get dashboard_habits_info =>
      'عادت‌های تازه بسازید و پیشرفتتان را دنبال کنید.';

  @override
  String get dashboard_tasks => 'کارها';

  @override
  String get dashboard_tasks_info => 'کارهای پیش رو را برنامه‌ریزی کنید.';

  @override
  String get dashboard_notes => 'یادداشت‌ها و فهرست‌ها';

  @override
  String get dashboard_notes_info => 'ایده‌ها و فهرست کارهایتان را ثبت کنید.';

  @override
  String get feature_soon => 'به‌زودی در دسترس خواهد بود.';

  @override
  String get feature_pending => 'در حال توسعه';

  @override
  String get group_social => 'شبکه‌های اجتماعی';

  @override
  String get group_entertainment => 'سرگرمی';

  @override
  String get reminder_none => 'خاموش';

  @override
  String get reminder_toast => 'پیام کوتاه روی صفحه';

  @override
  String get reminder_notification => 'اعلان';

  @override
  String get reminder_overlay => 'پنجرهٔ روی برنامه';

  @override
  String get persian_feedback => 'ارسال پیام به پارسا در تلگرام';

  @override
  String get edition_footer => 'ساخته‌شده با ❤️';

  @override
  String get pomodoro_title => 'پومودورو';

  @override
  String get pomodoro_subtitle => 'تمرکز سفت‌وسخت با استراحت‌های حساب‌شده';

  @override
  String get pomodoro_tile_subtitle =>
      '۲۵ دقیقه تمرکز، ۵ دقیقه استراحت، با قفل برنامه‌ها';

  @override
  String get pomodoro_off_title => 'پومودورو خاموش است';

  @override
  String get pomodoro_off_info =>
      'هر وقت خواستی روشنش کن؛ تنظیماتت محفوظ می‌ماند.';

  @override
  String get pomodoro_turn_on => 'روشن کردن';

  @override
  String get pomodoro_cannot_disable =>
      'وسط جلسهٔ سخت‌گیرانه نمی‌شود خاموشش کرد';

  @override
  String get pomodoro_preset_classic => 'کلاسیک';

  @override
  String get pomodoro_preset_deep => 'کار عمیق';

  @override
  String get pomodoro_preset_light => 'سبک';

  @override
  String get pomodoro_preset_custom => 'دلخواه';

  @override
  String get pomodoro_plan => 'برنامهٔ زمانی';

  @override
  String get pomodoro_focus => 'تمرکز';

  @override
  String get pomodoro_short_break => 'استراحت کوتاه';

  @override
  String get pomodoro_long_break => 'استراحت بلند';

  @override
  String get pomodoro_rounds => 'پومودورو در هر بلوک';

  @override
  String get pomodoro_sets => 'تعداد بلوک‌ها';

  @override
  String pomodoro_minutes(String value) {
    return '$value دقیقه';
  }

  @override
  String pomodoro_hours(String hours) {
    return '$hours ساعت';
  }

  @override
  String pomodoro_hours_minutes(String hours, String minutes) {
    return '$hours ساعت و $minutes دقیقه';
  }

  @override
  String pomodoro_block_summary(String rounds, String duration, String rest) {
    return '$rounds پومودورو = $duration، بعد $rest استراحت';
  }

  @override
  String pomodoro_single_block_summary(String rounds, String duration) {
    return '$rounds پومودورو = $duration';
  }

  @override
  String pomodoro_total(String duration, String time) {
    return 'کل جلسه $duration · پایان حدود ساعت $time';
  }

  @override
  String get pomodoro_app_lock => 'قفل برنامه‌ها';

  @override
  String get pomodoro_locked_apps => 'قفل در زمان تمرکز';

  @override
  String get pomodoro_locked_apps_empty =>
      'برنامه‌های حواس‌پرت‌کن را انتخاب کن';

  @override
  String pomodoro_apps_count(String count) {
    return '$count برنامه';
  }

  @override
  String get pomodoro_break_apps => 'آزاد در استراحت';

  @override
  String get pomodoro_break_apps_info =>
      'فقط تا پایان استراحت؛ بعد خودکار قفل می‌شوند';

  @override
  String get pomodoro_break_apps_empty => 'هیچ‌کدام؛ در استراحت هم قفل‌اند';

  @override
  String get pomodoro_pick_locked_first =>
      'اول برنامه‌های قفل‌شده را انتخاب کن';

  @override
  String get pomodoro_import_focus => 'افزودن برنامه‌های حالت تمرکز';

  @override
  String get pomodoro_import_none => 'فهرست حالت تمرکز خالی است';

  @override
  String get pomodoro_shorts_note =>
      'ریلز، شورتس، اسپاتلایت و تیک‌تاک در کل جلسه بسته‌اند؛ حتی در استراحت.';

  @override
  String get pomodoro_strictness => 'میزان سخت‌گیری';

  @override
  String get pomodoro_flexible => 'معمولی';

  @override
  String get pomodoro_flexible_info => 'با یک تأیید می‌توانی جلسه را تمام کنی';

  @override
  String get pomodoro_strict => 'سخت‌گیرانه';

  @override
  String get pomodoro_strict_info =>
      'پایان‌دادن جلسه فقط بعد از ۶۰ ثانیه صبر و نوشتن یک جمله';

  @override
  String get pomodoro_iron => 'آهنین';

  @override
  String get pomodoro_iron_info =>
      'جلسه را نمی‌شود متوقف کرد؛ فقط خروج اضطراری و تماس‌ها';

  @override
  String get pomodoro_lock_settings => 'قفل تنظیمات گوشی';

  @override
  String get pomodoro_lock_settings_info =>
      'جلوی حذف برنامه یا خاموش‌کردن قفل را می‌گیرد';

  @override
  String get pomodoro_dnd => '«مزاحم نشوید» در زمان تمرکز';

  @override
  String get pomodoro_dnd_info => 'در استراحت اعلان‌ها برمی‌گردند';

  @override
  String get pomodoro_start => 'شروع تمرکز';

  @override
  String get pomodoro_confirm_title => 'آماده‌ای؟';

  @override
  String pomodoro_confirm_flexible(String duration) {
    return '$duration تمرکز و استراحت از همین الان شروع می‌شود.';
  }

  @override
  String pomodoro_confirm_strict(String duration) {
    return '$duration از همین الان شروع می‌شود. پایان زودتر جلسه فقط با ۶۰ ثانیه صبر و نوشتن یک جمله ممکن است.';
  }

  @override
  String pomodoro_confirm_iron(String duration) {
    return '$duration از همین الان شروع می‌شود و تا پایان نمی‌شود متوقفش کرد.';
  }

  @override
  String get pomodoro_confirm_button => 'شروع کن';

  @override
  String get pomodoro_error_no_apps => 'حداقل یک برنامه برای قفل انتخاب کن';

  @override
  String get pomodoro_error_too_long => 'هر جلسه حداکثر ۱۲ ساعت است';

  @override
  String get pomodoro_error_permissions => 'اول دسترسی‌های لازم را فعال کن';

  @override
  String get pomodoro_error_generic => 'جلسه شروع نشد';

  @override
  String get pomodoro_permissions_title => 'راه‌اندازی یک‌باره';

  @override
  String get pomodoro_permissions_info => 'لازم برای قفلی که دور زده نشود';

  @override
  String get pomodoro_perm_accessibility => 'دسترسی‌پذیری (قفل و ویدیوی کوتاه)';

  @override
  String get pomodoro_perm_overlay => 'نمایش روی برنامه‌ها';

  @override
  String get pomodoro_perm_usage => 'دسترسی به آمار استفاده';

  @override
  String get pomodoro_perm_notifications => 'اعلان‌ها';

  @override
  String get pomodoro_perm_alarms => 'زنگ دقیق (پایان سر وقت استراحت)';

  @override
  String get pomodoro_perm_battery => 'استفادهٔ بدون محدودیت از باتری';

  @override
  String get pomodoro_perm_dnd => 'دسترسی «مزاحم نشوید»';

  @override
  String get pomodoro_required => 'ضروری';

  @override
  String get pomodoro_recommended => 'پیشنهادی';

  @override
  String get pomodoro_grant => 'فعال کن';

  @override
  String pomodoro_round_of(String current, String total) {
    return 'پومودورو $current از $total';
  }

  @override
  String pomodoro_next(String phase, String duration) {
    return 'بعدی: $phase · $duration';
  }

  @override
  String get pomodoro_next_finish => 'آخرین دور تمرکز این جلسه';

  @override
  String get pomodoro_locked_now => 'الان قفل است';

  @override
  String get pomodoro_open_now => 'در این استراحت باز است';

  @override
  String get pomodoro_skip_break => 'برگشتم سر کار';

  @override
  String get pomodoro_filter_off =>
      'دسترسی‌پذیری خاموش است؛ تا روشن نشود اینستاگرام، یوتیوب و مانند آن‌ها بسته می‌مانند.';

  @override
  String get pomodoro_turn_on_accessibility => 'روشن کردن دسترسی‌پذیری';

  @override
  String get pomodoro_end => 'پایان جلسه';

  @override
  String get pomodoro_end_confirm => 'دورهای باقی‌مانده لغو می‌شوند.';

  @override
  String get pomodoro_emergency_exit => 'رها کردن جلسه';

  @override
  String pomodoro_pass_button(String left) {
    return 'خروج اضطراری ۵ دقیقه‌ای ($left از ۳)';
  }

  @override
  String pomodoro_pass_info(String left) {
    return 'برنامه‌های قفل‌شده ۵ دقیقه باز می‌شوند؛ ریلز و شورتس بسته می‌مانند و زمان جلسه ادامه دارد. امروز $left سهمیه داری.';
  }

  @override
  String get pomodoro_pass_use => 'استفاده از سهمیه';

  @override
  String get pomodoro_pass_none =>
      'سهمیه‌های اضطراری امروز تمام شده؛ فردا دوباره ۳ تا داری.';

  @override
  String get pomodoro_pass_title => 'خروج اضطراری';

  @override
  String get pomodoro_pass_active => 'برنامه‌ها موقتاً باز هستند';

  @override
  String get pomodoro_pass_end => 'قفل دوباره و برگشت به تمرکز';

  @override
  String get pomodoro_pass_note =>
      'در هر سه حالت، روزی ۳ خروج اضطراری ۵ دقیقه‌ای داری.';

  @override
  String pomodoro_exit_wait(String seconds) {
    return '$seconds ثانیه صبر کن. واقعاً می‌خواهی کنار بکشی؟';
  }

  @override
  String get pomodoro_exit_type => 'برای پایان جلسه این جمله را بنویس:';

  @override
  String get pomodoro_exit_phrase => 'می‌خواهم تمرکزم را رها کنم';

  @override
  String get pomodoro_exit_wrong => 'جمله درست نیست';

  @override
  String get pomodoro_exit_keep => 'ادامه می‌دهم';

  @override
  String get pomodoro_iron_locked =>
      'حالت آهنین: جلسه تا پایان آخرین تمرکز متوقف نمی‌شود.';

  @override
  String get pomodoro_done_title => 'آفرین! جلسه کامل شد';

  @override
  String pomodoro_done_info(String count) {
    return '$count پومودورو کامل کردی';
  }

  @override
  String get pomodoro_stopped_title => 'جلسه زودتر تمام شد';

  @override
  String pomodoro_stopped_info(String done, String total) {
    return '$done از $total پومودورو کامل شد';
  }

  @override
  String get pomodoro_today => 'امروز';

  @override
  String pomodoro_today_stats(String rounds, String duration) {
    return '$rounds پومودورو · $duration تمرکز';
  }

  @override
  String get pomodoro_dashboard_idle => 'یک بلوک تمرکز سفت‌وسخت شروع کن';

  @override
  String pomodoro_live(String phase, String time) {
    return '$phase · $time مانده';
  }

  @override
  String get pomodoro_exit_confirm => 'پایان جلسه';
}
