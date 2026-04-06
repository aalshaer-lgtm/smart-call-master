import { useState } from "react";
import { useNavigate } from "react-router";
import { Phone, Shield, CheckCircle2, Smartphone } from "lucide-react";
import { Button } from "../components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "../components/ui/card";
import { Checkbox } from "../components/ui/checkbox";
import { useLanguage } from "../contexts/LanguageContext";

export default function Permissions() {
  const { t } = useLanguage();
  const navigate = useNavigate();
  const [permissions, setPermissions] = useState({
    contacts: false,
    phoneState: false,
    overlay: false,
  });

  const allGranted = permissions.contacts && permissions.phoneState && permissions.overlay;

  const handleGrantPermission = (permission: keyof typeof permissions) => {
    setPermissions((prev) => ({ ...prev, [permission]: true }));
  };

  const handleContinue = () => {
    if (allGranted) {
      localStorage.setItem("smartcall_permissions", "granted");
      navigate("/");
    }
  };

  const permissionItems = [
    {
      id: "contacts" as const,
      icon: Phone,
      title: t("contactsPermission"),
      description: t("contactsPermissionDesc"),
      required: true,
    },
    {
      id: "phoneState" as const,
      icon: Smartphone,
      title: t("phonePermission"),
      description: t("phonePermissionDesc"),
      required: true,
    },
    {
      id: "overlay" as const,
      icon: Shield,
      title: t("notificationsPermission"),
      description: t("notificationsPermissionDesc"),
      required: true,
    },
  ];

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 dark:from-gray-900 dark:to-gray-800 flex items-center justify-center p-4">
      <div className="w-full max-w-md">
        {/* Header */}
        <div className="text-center mb-6">
          <div className="w-16 h-16 bg-gradient-to-br from-blue-500 to-indigo-600 rounded-2xl flex items-center justify-center shadow-lg mx-auto mb-3">
            <Shield className="w-8 h-8 text-white" />
          </div>
          <h1 className="text-2xl font-bold text-gray-900 dark:text-white mb-1">
            {t("permissionRequired")}
          </h1>
          <p className="text-sm text-gray-600 dark:text-gray-400">
            {t("permissionRequiredDesc")}
          </p>
        </div>

        {/* Permissions List */}
        <div className="space-y-3 mb-4">
          {permissionItems.map((item) => {
            const Icon = item.icon;
            const granted = permissions[item.id];

            return (
              <Card
                key={item.id}
                className={`border-2 transition-all ${
                  granted
                    ? "border-green-500 bg-green-50 dark:bg-green-900/20"
                    : "border-gray-200 dark:border-gray-700"
                }`}
              >
                <CardHeader className="pb-2">
                  <div className="flex items-start justify-between">
                    <div className="flex items-start gap-2 flex-1 min-w-0">
                      <div
                        className={`w-10 h-10 rounded-lg flex items-center justify-center flex-shrink-0 ${
                          granted
                            ? "bg-green-500 text-white"
                            : "bg-gray-100 dark:bg-gray-800 text-gray-600 dark:text-gray-400"
                        }`}
                      >
                        <Icon className="w-5 h-5" />
                      </div>
                      <div className="flex-1 min-w-0">
                        <CardTitle className="text-sm mb-0.5">{item.title}</CardTitle>
                        <CardDescription className="text-xs">{item.description}</CardDescription>
                        {item.required && (
                          <span className="inline-block mt-1 text-[10px] font-medium text-red-600 dark:text-red-400">
                            {t("required")}
                          </span>
                        )}
                      </div>
                    </div>
                    {granted && <CheckCircle2 className="w-5 h-5 text-green-500 flex-shrink-0 ml-2" />}
                  </div>
                </CardHeader>
                <CardContent className="pt-0">
                  {!granted && (
                    <Button
                      onClick={() => handleGrantPermission(item.id)}
                      className="w-full h-9 text-xs"
                      variant="default"
                    >
                      {t("grantPermission")}
                    </Button>
                  )}
                  {granted && (
                    <div className="flex items-center gap-2 text-green-700 dark:text-green-400">
                      <Checkbox checked disabled />
                      <span className="text-xs font-medium">{t("permissionGranted")}</span>
                    </div>
                  )}
                </CardContent>
              </Card>
            );
          })}
        </div>

        {/* Continue Button */}
        <Card className="border-2 border-blue-500">
          <CardContent className="pt-4 pb-4">
            <Button
              onClick={handleContinue}
              disabled={!allGranted}
              className="w-full h-11 text-sm"
              size="lg"
            >
              {allGranted ? t("continueToApp") : t("grantAllToContinue")}
            </Button>
            {!allGranted && (
              <p className="text-xs text-gray-600 dark:text-gray-400 text-center mt-2">
                {t("allPermissionsRequired")}
              </p>
            )}
          </CardContent>
        </Card>

        {/* Info */}
        <div className="mt-4 p-3 bg-white dark:bg-gray-800 rounded-lg border border-gray-200 dark:border-gray-700">
          <p className="text-xs text-gray-600 dark:text-gray-400 text-center">
            <strong>{t("noteDemo")}</strong> {t("noteDemoPermissions")}
          </p>
        </div>
      </div>
    </div>
  );
}