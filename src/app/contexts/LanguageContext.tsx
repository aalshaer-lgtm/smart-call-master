import { createContext, useContext, useState, useEffect, ReactNode } from "react";

type Language = "en" | "ar";

interface LanguageContextType {
  language: Language;
  setLanguage: (lang: Language) => void;
  t: (key: string) => string;
  isRTL: boolean;
}

const translations = {
  en: {
    // Header
    appName: "Smart Call Master",
    appSubtitle: "Caller Announcements",
    settings: "Settings",
    
    // Dashboard
    callAnnouncementService: "Call Announcement Service",
    serviceActive: "Service is active and will announce incoming calls",
    serviceInactive: "Enable to start announcing caller names",
    active: "Active",
    inactive: "Inactive",
    permissionsRequired: "Permissions Required",
    permissionsRequiredDesc: "Grant necessary permissions to enable the service",
    grantPermissions: "Grant Permissions",
    testCallAnnouncements: "Test Call Announcements",
    testCallAnnouncementsDesc: "Simulate incoming calls to test the announcement feature",
    call: "Call",
    noteDemo: "Note:",
    noteDemoDesc: "In a real app, this would automatically detect incoming calls and announce them using Text-to-Speech. This demo simulates the visual overlay and announcement text.",
    
    // Features
    autoLanguageDetection: "Automatic Language Detection",
    autoLanguageDetectionDesc: "Detects Arabic and English names automatically and switches TTS locale accordingly",
    numberAnnouncement: "Number Announcement",
    numberAnnouncementDesc: "Unknown numbers are announced digit by digit for clarity",
    customizableSettings: "Customizable Settings",
    customizableSettingsDesc: "Adjust voice pitch, speech rate, and display font size to your preference",
    
    // Permissions
    permissionRequired: "Permission Required",
    permissionRequiredDesc: "Smart Call Master needs these permissions to announce incoming calls",
    phonePermission: "Phone State Access",
    phonePermissionDesc: "Required to detect incoming calls",
    contactsPermission: "Contacts Access",
    contactsPermissionDesc: "To identify caller names from your contacts",
    notificationsPermission: "Notifications",
    notificationsPermissionDesc: "To show overlay during incoming calls",
    required: "REQUIRED",
    grantPermission: "Grant Permission",
    permissionGranted: "Permission Granted",
    continueToApp: "Continue to Dashboard",
    grantAllToContinue: "Grant All Permissions to Continue",
    allPermissionsRequired: "All permissions are required for Smart Call Master to function",
    noteDemoPermissions: "This is a demo. In a real app, these would trigger native permission dialogs on Android and iOS.",
    
    // Settings
    customizeVoiceDisplay: "Customize voice and display",
    voiceSettings: "Voice Settings",
    voiceSettingsDesc: "Adjust Text-to-Speech voice characteristics",
    voicePitch: "Voice Pitch",
    lower: "Lower",
    normal: "Normal",
    higher: "Higher",
    voicePitchDesc: "Adjusts the pitch of the announcement voice",
    speechRate: "Speech Rate",
    slower: "Slower",
    faster: "Faster",
    speechRateDesc: "Controls how fast the caller name is announced",
    testVoiceSettings: "Test Voice Settings",
    testVoiceSettingsNote: "In a real app, this would play a sample announcement",
    displaySettings: "Display Settings",
    displaySettingsDesc: "Customize the incoming call overlay appearance",
    callerNameFontSize: "Caller Name Font Size",
    small: "Small",
    medium: "Medium",
    large: "Large",
    fontSizeDesc: "Size of the caller name text on the overlay",
    imageDisplayMode: "Image Display Mode",
    circle: "Circle",
    fullScreen: "Full Screen",
    imageDisplayModeDesc: "Choose how the caller image is displayed",
    circleSize: "Circle Size",
    circleSizeDesc: "Size of the caller image circle",
    preview: "Preview",
    accessibilityFeatures: "Accessibility Features",
    highContrast: "High contrast overlay for improved visibility",
    rtlSupport: "RTL (Right-to-Left) support for Arabic names",
    autoLanguageDetectionFeature: "Automatic language detection for TTS",
    digitByDigit: "Digit-by-digit announcement for unknown numbers",
    
    // Language Settings
    appLanguage: "App Language",
    appLanguageDesc: "Change the interface language",
    english: "English",
    arabic: "Arabic",
    
    // Overlay
    announcing: "Announcing",
    incomingCallFrom: "Incoming call from",
    incomingCallFromNumber: "Incoming call from number:",
    ttsLocale: "TTS Locale:",
    dismiss: "Dismiss",
    overlayNote: "This is a simulation. Real app would use device TTS.",
  },
  ar: {
    // Header
    appName: "مدير المكالمات الذكي",
    appSubtitle: "إعلانات المتصل",
    settings: "الإعدادات",
    
    // Dashboard
    callAnnouncementService: "خدمة الإعلان عن المكالمات",
    serviceActive: "الخدمة نشطة وستعلن عن المكالمات الواردة",
    serviceInactive: "قم بالتفعيل لبدء الإعلان عن أسماء المتصلين",
    active: "نشط",
    inactive: "غير نشط",
    permissionsRequired: "الأذونات مطلوبة",
    permissionsRequiredDesc: "امنح الأذونات اللازمة لتفعيل الخدمة",
    grantPermissions: "منح الأذونات",
    testCallAnnouncements: "اختبار إعلانات المكالمات",
    testCallAnnouncementsDesc: "محاكاة المكالمات الواردة لاختبار ميزة الإعلان",
    call: "اتصال",
    noteDemo: "ملاحظة:",
    noteDemoDesc: "في التطبيق الحقيقي، سيكتشف المكالمات الواردة تلقائيًا ويعلن عنها باستخدام تحويل النص إلى كلام. هذا العرض يحاكي التراكب المرئي ونص الإعلان.",
    
    // Features
    autoLanguageDetection: "الكشف التلقائي عن اللغة",
    autoLanguageDetectionDesc: "يكتشف الأسماء العربية والإنجليزية تلقائيًا ويبدل إعدادات TTS وفقًا لذلك",
    numberAnnouncement: "الإعلان عن الأرقام",
    numberAnnouncementDesc: "يتم الإعلان عن الأرقام غير المعروفة رقمًا بعد رقم من أجل الوضوح",
    customizableSettings: "إعدادات قابلة للتخصيص",
    customizableSettingsDesc: "اضبط نبرة الصوت وسرعة الكلام وحجم خط العرض حسب تفضيلاتك",
    
    // Permissions
    permissionRequired: "الإذن مطلوب",
    permissionRequiredDesc: "يحتاج مدير المكالمات الذكي إلى هذه الأذونات للإعلان عن المكالمات الواردة",
    phonePermission: "الوصول إلى حالة الهاتف",
    phonePermissionDesc: "مطلوب لاكتشاف المكالمات الواردة",
    contactsPermission: "الوصول إلى جهات الاتصال",
    contactsPermissionDesc: "لتحديد أسماء المتصلين من جهات الاتصال الخاصة بك",
    notificationsPermission: "الإشعارات",
    notificationsPermissionDesc: "لإظهار التراكب أثناء المكالمات الواردة",
    required: "مطلوب",
    grantPermission: "منح الإذن",
    permissionGranted: "تم منح الإذن",
    continueToApp: "المتابعة إلى لوحة التحكم",
    grantAllToContinue: "امنح جميع الأذونات للمتابعة",
    allPermissionsRequired: "جميع الأذونات مطلوبة لعمل مدير المكالمات الذكي",
    noteDemoPermissions: "هذا عرض توضيحي. في التطبيق الحقيقي، سيؤدي هذا إلى تشغيل مربعات حوار الأذونات الأصلية على Android و iOS.",
    
    // Settings
    customizeVoiceDisplay: "تخصيص الصوت والعرض",
    voiceSettings: "إعدادات الصوت",
    voiceSettingsDesc: "ضبط خصائص صوت تحويل النص إلى كلام",
    voicePitch: "نبرة الصوت",
    lower: "أقل",
    normal: "عادي",
    higher: "أعلى",
    voicePitchDesc: "يضبط نبرة صوت الإعلان",
    speechRate: "سرعة الكلام",
    slower: "أبطأ",
    faster: "أسرع",
    speechRateDesc: "يتحكم في سرعة الإعلان عن اسم المتصل",
    testVoiceSettings: "اختبار إعدادات الصوت",
    testVoiceSettingsNote: "في التطبيق الحقيقي، سيقوم هذا بتشغيل نموذج للإعلان",
    displaySettings: "إعدادات العرض",
    displaySettingsDesc: "تخصيص مظهر تراكب المكالمات الواردة",
    callerNameFontSize: "حجم خط اسم المتصل",
    small: "صغير",
    medium: "متوسط",
    large: "كبير",
    fontSizeDesc: "حجم نص اسم المتصل على التراكب",
    imageDisplayMode: "وضع عرض الصورة",
    circle: "دائري",
    fullScreen: "ملء الشاشة",
    imageDisplayModeDesc: "اختر كيفية عرض صورة المتصل",
    circleSize: "حجم الدائرة",
    circleSizeDesc: "حجم دائرة صورة المتصل",
    preview: "معاينة",
    accessibilityFeatures: "ميزات إمكانية الوصول",
    highContrast: "تراكب عالي التباين لتحسين الرؤية",
    rtlSupport: "دعم الكتابة من اليمين إلى اليسار للأسماء العربية",
    autoLanguageDetectionFeature: "الكشف التلقائي عن اللغة لـ TTS",
    digitByDigit: "الإعلان رقمًا بعد رقم للأرقام غير المعروفة",
    
    // Language Settings
    appLanguage: "لغة التطبيق",
    appLanguageDesc: "تغيير لغة الواجهة",
    english: "الإنجليزية",
    arabic: "العربية",
    
    // Overlay
    announcing: "الإعلان",
    incomingCallFrom: "مكالمة واردة من",
    incomingCallFromNumber: "مكالمة واردة من رقم:",
    ttsLocale: "لغة TTS:",
    dismiss: "إغلاق",
    overlayNote: "هذا محاكاة. التطبيق الحقيقي سيستخدم TTS الجهاز.",
  },
};

const LanguageContext = createContext<LanguageContextType | undefined>(undefined);

export function LanguageProvider({ children }: { children: ReactNode }) {
  const [language, setLanguageState] = useState<Language>("en");

  useEffect(() => {
    const savedLanguage = localStorage.getItem("smartcall_language") as Language;
    if (savedLanguage && (savedLanguage === "en" || savedLanguage === "ar")) {
      setLanguageState(savedLanguage);
      document.documentElement.dir = savedLanguage === "ar" ? "rtl" : "ltr";
      document.documentElement.lang = savedLanguage;
    }
  }, []);

  const setLanguage = (lang: Language) => {
    setLanguageState(lang);
    localStorage.setItem("smartcall_language", lang);
    document.documentElement.dir = lang === "ar" ? "rtl" : "ltr";
    document.documentElement.lang = lang;
  };

  const t = (key: string): string => {
    return translations[language][key as keyof typeof translations.en] || key;
  };

  const isRTL = language === "ar";

  return (
    <LanguageContext.Provider value={{ language, setLanguage, t, isRTL }}>
      {children}
    </LanguageContext.Provider>
  );
}

export function useLanguage() {
  const context = useContext(LanguageContext);
  if (context === undefined) {
    throw new Error("useLanguage must be used within a LanguageProvider");
  }
  return context;
}
