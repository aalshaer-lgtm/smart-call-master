import { useState, useEffect } from "react";
import { Link, useNavigate } from "react-router";
import { Phone, Volume2, Shield, Settings as SettingsIcon } from "lucide-react";
import { Button } from "../components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "../components/ui/card";
import { Switch } from "../components/ui/switch";
import IncomingCallOverlay from "../components/IncomingCallOverlay";
import { useLanguage } from "../contexts/LanguageContext";

export default function Dashboard() {
  const { t, language } = useLanguage();
  const navigate = useNavigate();
  const [serviceEnabled, setServiceEnabled] = useState(false);
  const [permissionsGranted, setPermissionsGranted] = useState(false);
  const [showCallOverlay, setShowCallOverlay] = useState(false);
  const [currentCaller, setCurrentCaller] = useState<{
    name: string;
    number: string;
    photo: string;
    language: "en" | "ar";
  } | null>(null);

  useEffect(() => {
    // Check if permissions were granted
    const permissions = localStorage.getItem("smartcall_permissions");
    setPermissionsGranted(permissions === "granted");
    
    // Check service state
    const service = localStorage.getItem("smartcall_service");
    setServiceEnabled(service === "enabled");
  }, []);

  const handleToggleService = (checked: boolean) => {
    if (!permissionsGranted) {
      navigate("/permissions");
      return;
    }
    setServiceEnabled(checked);
    localStorage.setItem("smartcall_service", checked ? "enabled" : "disabled");
  };

  const simulateIncomingCall = (caller: { name: string; number: string; photo: string; language: "en" | "ar" }) => {
    setCurrentCaller(caller);
    setShowCallOverlay(true);
    setTimeout(() => {
      setShowCallOverlay(false);
      setCurrentCaller(null);
    }, 8000);
  };

  const mockContacts = [
    { name: "Ahmed Hassan", number: "+966501234567", photo: "https://images.unsplash.com/photo-1771766691105-455a273c6ca6?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400", language: "ar" as const },
    { name: "Sarah Johnson", number: "+1234567890", photo: "https://images.unsplash.com/photo-1689600944138-da3b150d9cb8?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400", language: "en" as const },
    { name: "محمد علي", number: "+971501234567", photo: "https://images.unsplash.com/photo-1655249481446-25d575f1c054?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400", language: "ar" as const },
  ];

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 dark:from-gray-900 dark:to-gray-800">
      {/* Header */}
      <header className="bg-white dark:bg-gray-800 shadow-sm border-b border-gray-200 dark:border-gray-700">
        <div className="px-4 py-3">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-2">
              <div className="w-10 h-10 bg-gradient-to-br from-blue-500 to-indigo-600 rounded-xl flex items-center justify-center shadow-lg">
                <Phone className="w-5 h-5 text-white" />
              </div>
              <div>
                <h1 className="text-lg font-bold text-gray-900 dark:text-white">{t("appName")}</h1>
                <p className="text-xs text-gray-600 dark:text-gray-400">{t("appSubtitle")}</p>
              </div>
            </div>
            <Link to="/settings">
              <Button variant="ghost" size="icon" className="h-9 w-9">
                <SettingsIcon className="w-5 h-5" />
              </Button>
            </Link>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="px-4 py-4 pb-6">
        {/* Service Toggle Card */}
        <Card className="mb-4 border-2 shadow-lg">
          <CardHeader className="pb-3">
            <CardTitle className="flex items-center gap-2 text-base">
              <Volume2 className="w-5 h-5 text-blue-500" />
              {t("callAnnouncementService")}
            </CardTitle>
            <CardDescription className="text-xs">
              {serviceEnabled
                ? t("serviceActive")
                : t("serviceInactive")}
            </CardDescription>
          </CardHeader>
          <CardContent>
            <div className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-800 rounded-lg">
              <div className="flex items-center gap-2">
                <div
                  className={`w-2.5 h-2.5 rounded-full animate-pulse ${
                    serviceEnabled ? "bg-green-500" : "bg-gray-400"
                  }`}
                />
                <span className="text-sm font-medium text-gray-900 dark:text-white">
                  {serviceEnabled ? t("active") : t("inactive")}
                </span>
              </div>
              <Switch
                checked={serviceEnabled}
                onCheckedChange={handleToggleService}
                className="data-[state=checked]:bg-green-500"
              />
            </div>

            {!permissionsGranted && (
              <div className="mt-3 p-3 bg-amber-50 dark:bg-amber-900/20 border border-amber-200 dark:border-amber-800 rounded-lg">
                <div className="flex items-start gap-2">
                  <Shield className="w-4 h-4 text-amber-600 dark:text-amber-400 mt-0.5 flex-shrink-0" />
                  <div className="flex-1 min-w-0">
                    <p className="text-xs font-medium text-amber-900 dark:text-amber-100">
                      {t("permissionsRequired")}
                    </p>
                    <p className="text-xs text-amber-700 dark:text-amber-300 mt-0.5">
                      {t("permissionsRequiredDesc")}
                    </p>
                    <Button
                      onClick={() => navigate("/permissions")}
                      size="sm"
                      className="mt-2 h-8 text-xs bg-amber-600 hover:bg-amber-700"
                    >
                      {t("grantPermissions")}
                    </Button>
                  </div>
                </div>
              </div>
            )}
          </CardContent>
        </Card>

        {/* Demo Section */}
        {serviceEnabled && permissionsGranted && (
          <Card className="border-2 shadow-lg mb-4">
            <CardHeader className="pb-3">
              <CardTitle className="text-base">{t("testCallAnnouncements")}</CardTitle>
              <CardDescription className="text-xs">
                {t("testCallAnnouncementsDesc")}
              </CardDescription>
            </CardHeader>
            <CardContent>
              <div className="grid gap-3">
                {mockContacts.map((contact, index) => (
                  <div
                    key={index}
                    className="flex items-center justify-between p-3 border border-gray-200 dark:border-gray-700 rounded-lg hover:bg-gray-50 dark:hover:bg-gray-800 transition-colors"
                  >
                    <div className="flex items-center gap-2 min-w-0 flex-1">
                      <img
                        src={contact.photo}
                        alt={contact.name}
                        className="w-10 h-10 rounded-full object-cover flex-shrink-0"
                      />
                      <div className="min-w-0 flex-1">
                        <p 
                          className={`text-sm font-medium text-gray-900 dark:text-white truncate ${language === "ar" ? "text-right" : "text-left"}`} 
                          dir={contact.language === "ar" ? "rtl" : "ltr"}
                        >
                          {contact.name}
                        </p>
                        <p className={`text-xs text-gray-600 dark:text-gray-400 truncate ${language === "ar" ? "text-right" : "text-left"}`}>
                          {contact.number}
                        </p>
                      </div>
                    </div>
                    <Button
                      onClick={() => simulateIncomingCall(contact)}
                      size="sm"
                      className="gap-1.5 h-8 text-xs flex-shrink-0 ml-2"
                    >
                      <Phone className="w-3.5 h-3.5" />
                      {t("call")}
                    </Button>
                  </div>
                ))}
              </div>

              <div className="mt-4 p-3 bg-blue-50 dark:bg-blue-900/20 border border-blue-200 dark:border-blue-800 rounded-lg">
                <p className="text-xs text-blue-900 dark:text-blue-100">
                  <strong>{t("noteDemo")}</strong> {t("noteDemoDesc")}
                </p>
              </div>
            </CardContent>
          </Card>
        )}

        {/* Feature Cards */}
        <div className="grid grid-cols-1 gap-3">
          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm">{t("autoLanguageDetection")}</CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-xs text-gray-600 dark:text-gray-400">
                {t("autoLanguageDetectionDesc")}
              </p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm">{t("numberAnnouncement")}</CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-xs text-gray-600 dark:text-gray-400">
                {t("numberAnnouncementDesc")}
              </p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm">{t("customizableSettings")}</CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-xs text-gray-600 dark:text-gray-400">
                {t("customizableSettingsDesc")}
              </p>
            </CardContent>
          </Card>
        </div>
      </main>

      {/* Incoming Call Overlay */}
      {showCallOverlay && currentCaller && (
        <IncomingCallOverlay
          callerName={currentCaller.name}
          callerNumber={currentCaller.number}
          callerPhoto={currentCaller.photo}
          language={currentCaller.language}
          onDismiss={() => setShowCallOverlay(false)}
        />
      )}
    </div>
  );
}