import { useState, useEffect } from "react";
import { Link } from "react-router";
import { ArrowLeft, ArrowRight, Volume2, Type, Gauge, Languages } from "lucide-react";
import { Button } from "../components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "../components/ui/card";
import { Slider } from "../components/ui/slider";
import { Label } from "../components/ui/label";
import { useLanguage } from "../contexts/LanguageContext";

export default function Settings() {
  const { t, language, setLanguage } = useLanguage();
  const [voicePitch, setVoicePitch] = useState([1.0]);
  const [speechRate, setSpeechRate] = useState([1.0]);
  const [fontSize, setFontSize] = useState([60]);
  const [imageMode, setImageMode] = useState<"circle" | "fullscreen">("circle");
  const [circleSize, setCircleSize] = useState([130]);

  useEffect(() => {
    // Load saved settings
    const savedPitch = localStorage.getItem("smartcall_pitch");
    const savedRate = localStorage.getItem("smartcall_rate");
    const savedFontSize = localStorage.getItem("smartcall_fontSize");
    const savedImageMode = localStorage.getItem("smartcall_imageMode");
    const savedCircleSize = localStorage.getItem("smartcall_circleSize");

    if (savedPitch) setVoicePitch([parseFloat(savedPitch)]);
    if (savedRate) setSpeechRate([parseFloat(savedRate)]);
    if (savedFontSize) setFontSize([parseInt(savedFontSize)]);
    if (savedImageMode) setImageMode(savedImageMode as "circle" | "fullscreen");
    if (savedCircleSize) setCircleSize([parseInt(savedCircleSize)]);
  }, []);

  const handlePitchChange = (value: number[]) => {
    setVoicePitch(value);
    localStorage.setItem("smartcall_pitch", value[0].toString());
  };

  const handleRateChange = (value: number[]) => {
    setSpeechRate(value);
    localStorage.setItem("smartcall_rate", value[0].toString());
  };

  const handleFontSizeChange = (value: number[]) => {
    setFontSize(value);
    localStorage.setItem("smartcall_fontSize", value[0].toString());
  };

  const handleImageModeChange = (mode: "circle" | "fullscreen") => {
    setImageMode(mode);
    localStorage.setItem("smartcall_imageMode", mode);
  };

  const handleCircleSizeChange = (value: number[]) => {
    setCircleSize(value);
    localStorage.setItem("smartcall_circleSize", value[0].toString());
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 dark:from-gray-900 dark:to-gray-800">
      {/* Header */}
      <header className="bg-white dark:bg-gray-800 shadow-sm border-b border-gray-200 dark:border-gray-700">
        <div className="px-4 py-3">
          <div className="flex items-center gap-2">
            <Link to="/">
              <Button variant="ghost" size="icon" className="h-9 w-9">
                {language === "ar" ? (
                  <ArrowRight className="w-5 h-5" />
                ) : (
                  <ArrowLeft className="w-5 h-5" />
                )}
              </Button>
            </Link>
            <div>
              <h1 className="text-lg font-bold text-gray-900 dark:text-white">{t("settings")}</h1>
              <p className="text-xs text-gray-600 dark:text-gray-400">
                {t("customizeVoiceDisplay")}
              </p>
            </div>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="px-4 py-4 pb-6">
        {/* Language Settings */}
        <Card className="mb-4 border-2 shadow-lg border-indigo-200 dark:border-indigo-800">
          <CardHeader className="pb-3">
            <CardTitle className="flex items-center gap-2 text-base">
              <Languages className="w-5 h-5 text-indigo-500" />
              {t("appLanguage")}
            </CardTitle>
            <CardDescription className="text-xs">{t("appLanguageDesc")}</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="grid grid-cols-2 gap-2">
              <Button
                variant={language === "en" ? "default" : "outline"}
                className="h-auto py-3 flex-col gap-2"
                onClick={() => setLanguage("en")}
              >
                <span className="text-2xl">🇬🇧</span>
                <span className="text-xs font-medium">{t("english")}</span>
              </Button>
              <Button
                variant={language === "ar" ? "default" : "outline"}
                className="h-auto py-3 flex-col gap-2"
                onClick={() => setLanguage("ar")}
              >
                <span className="text-2xl">🇸🇦</span>
                <span className="text-xs font-medium">{t("arabic")}</span>
              </Button>
            </div>
          </CardContent>
        </Card>

        {/* Voice Settings */}
        <Card className="mb-4 border-2 shadow-lg">
          <CardHeader className="pb-3">
            <CardTitle className="flex items-center gap-2 text-base">
              <Volume2 className="w-5 h-5 text-blue-500" />
              {t("voiceSettings")}
            </CardTitle>
            <CardDescription className="text-xs">{t("voiceSettingsDesc")}</CardDescription>
          </CardHeader>
          <CardContent className="space-y-6">
            {/* Voice Pitch */}
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <Label className="text-sm font-medium">{t("voicePitch")}</Label>
                <span className="text-xs font-mono bg-gray-100 dark:bg-gray-800 px-2 py-1 rounded">
                  {voicePitch[0].toFixed(1)}x
                </span>
              </div>
              <Slider
                value={voicePitch}
                onValueChange={handlePitchChange}
                min={0.5}
                max={2.0}
                step={0.1}
                className="w-full"
              />
              <div className="flex justify-between text-[10px] text-gray-600 dark:text-gray-400">
                <span>{t("lower")}</span>
                <span>{t("normal")}</span>
                <span>{t("higher")}</span>
              </div>
              <p className="text-xs text-gray-600 dark:text-gray-400">
                {t("voicePitchDesc")}
              </p>
            </div>

            {/* Speech Rate */}
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <Label className="text-sm font-medium flex items-center gap-1.5">
                  <Gauge className="w-3.5 h-3.5" />
                  {t("speechRate")}
                </Label>
                <span className="text-xs font-mono bg-gray-100 dark:bg-gray-800 px-2 py-1 rounded">
                  {speechRate[0].toFixed(1)}x
                </span>
              </div>
              <Slider
                value={speechRate}
                onValueChange={handleRateChange}
                min={0.5}
                max={2.0}
                step={0.1}
                className="w-full"
              />
              <div className="flex justify-between text-[10px] text-gray-600 dark:text-gray-400">
                <span>{t("slower")}</span>
                <span>{t("normal")}</span>
                <span>{t("faster")}</span>
              </div>
              <p className="text-xs text-gray-600 dark:text-gray-400">
                {t("speechRateDesc")}
              </p>
            </div>

            {/* Test Button */}
            <div className="pt-3 border-t border-gray-200 dark:border-gray-700">
              <Button
                className="w-full gap-2 h-9 text-xs"
                onClick={() => {
                  if ("speechSynthesis" in window) {
                    window.speechSynthesis.cancel();
                    const sampleText = language === "ar"
                      ? "مكالمة واردة من أحمد حسن"
                      : "Incoming call from Ahmed Hassan";
                    const utterance = new SpeechSynthesisUtterance(sampleText);
                    utterance.pitch = voicePitch[0];
                    utterance.rate = speechRate[0];
                    utterance.volume = 1;
                    utterance.lang = language === "ar" ? "ar-SA" : "en-US";
                    const voices = window.speechSynthesis.getVoices();
                    const matchingVoice = voices.find((v) => v.lang.startsWith(language));
                    if (matchingVoice) utterance.voice = matchingVoice;
                    window.speechSynthesis.speak(utterance);
                  }
                }}
              >
                <Volume2 className="w-4 h-4" />
                {t("testVoiceSettings")}
              </Button>
              <p className="text-[10px] text-gray-600 dark:text-gray-400 text-center mt-1.5">
                {t("testVoiceSettingsNote")}
              </p>
            </div>
          </CardContent>
        </Card>

        {/* Display Settings */}
        <Card className="border-2 shadow-lg mb-4">
          <CardHeader className="pb-3">
            <CardTitle className="flex items-center gap-2 text-base">
              <Type className="w-5 h-5 text-purple-500" />
              {t("displaySettings")}
            </CardTitle>
            <CardDescription className="text-xs">{t("displaySettingsDesc")}</CardDescription>
          </CardHeader>
          <CardContent className="space-y-6">
            {/* Font Size */}
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <Label className="text-sm font-medium">{t("callerNameFontSize")}</Label>
                <span className="text-xs font-mono bg-gray-100 dark:bg-gray-800 px-2 py-1 rounded">
                  {fontSize[0]}sp
                </span>
              </div>
              <Slider
                value={fontSize}
                onValueChange={handleFontSizeChange}
                min={40}
                max={80}
                step={5}
                className="w-full"
              />
              <div className="flex justify-between text-[10px] text-gray-600 dark:text-gray-400">
                <span>{t("small")}</span>
                <span>{t("medium")}</span>
                <span>{t("large")}</span>
              </div>
              <p className="text-xs text-gray-600 dark:text-gray-400">
                {t("fontSizeDesc")}
              </p>
            </div>

            {/* Image Mode */}
            <div className="space-y-2">
              <Label className="text-sm font-medium">{t("imageDisplayMode")}</Label>
              <div className="grid grid-cols-2 gap-2">
                <Button
                  variant={imageMode === "circle" ? "default" : "outline"}
                  className="h-auto py-3 flex-col gap-2"
                  onClick={() => handleImageModeChange("circle")}
                >
                  <div className="w-8 h-8 bg-current opacity-30 rounded-full" />
                  <span className="text-xs font-medium">{t("circle")}</span>
                </Button>
                <Button
                  variant={imageMode === "fullscreen" ? "default" : "outline"}
                  className="h-auto py-3 flex-col gap-2"
                  onClick={() => handleImageModeChange("fullscreen")}
                >
                  <div className="w-8 h-8 bg-current opacity-30 rounded" />
                  <span className="text-xs font-medium">{t("fullScreen")}</span>
                </Button>
              </div>
              <p className="text-xs text-gray-600 dark:text-gray-400">
                {t("imageDisplayModeDesc")}
              </p>
            </div>

            {/* Circle Size - Only show when circle mode is active */}
            {imageMode === "circle" && (
              <div className="space-y-2">
                <div className="flex items-center justify-between">
                  <Label className="text-sm font-medium">{t("circleSize")}</Label>
                  <span className="text-xs font-mono bg-gray-100 dark:bg-gray-800 px-2 py-1 rounded">
                    {circleSize[0]}px
                  </span>
                </div>
                <Slider
                  value={circleSize}
                  onValueChange={handleCircleSizeChange}
                  min={100}
                  max={200}
                  step={5}
                  className="w-full"
                />
                <div className="flex justify-between text-[10px] text-gray-600 dark:text-gray-400">
                  <span>{t("small")} (100px)</span>
                  <span>{t("large")} (200px)</span>
                </div>
                <p className="text-xs text-gray-600 dark:text-gray-400">
                  {t("circleSizeDesc")}
                </p>
              </div>
            )}

            {/* Preview */}
            <div className="pt-3 border-t border-gray-200 dark:border-gray-700">
              <Label className="text-sm font-medium mb-2 block">{t("preview")}</Label>
              <div className="bg-gradient-to-br from-gray-800 to-gray-900 rounded-lg p-6 text-center overflow-hidden relative min-h-[200px] flex flex-col items-center justify-center">
                {imageMode === "fullscreen" ? (
                  <>
                    <div className="absolute inset-0 bg-gray-700 opacity-50" />
                    <div className="relative z-10">
                      <p
                        className="text-white font-bold mb-1.5"
                        style={{ fontSize: `${fontSize[0] * 0.3}px` }}
                      >
                        Ahmed Hassan
                      </p>
                      <p className="text-gray-400 text-xs">+966 50 123 4567</p>
                    </div>
                  </>
                ) : (
                  <>
                    <div
                      className="bg-gray-700 rounded-full mx-auto mb-3 flex items-center justify-center text-gray-500"
                      style={{ width: `${circleSize[0] * 0.6}px`, height: `${circleSize[0] * 0.6}px` }}
                    >
                      <span className="text-xs">Photo</span>
                    </div>
                    <p
                      className="text-white font-bold mb-1.5"
                      style={{ fontSize: `${fontSize[0] * 0.3}px` }}
                    >
                      Ahmed Hassan
                    </p>
                    <p className="text-gray-400 text-xs">+966 50 123 4567</p>
                  </>
                )}
              </div>
            </div>
          </CardContent>
        </Card>

        {/* Accessibility Info */}
        <Card className="border-2 border-blue-200 dark:border-blue-800 bg-blue-50 dark:bg-blue-900/20">
          <CardHeader className="pb-2">
            <CardTitle className="text-sm">{t("accessibilityFeatures")}</CardTitle>
          </CardHeader>
          <CardContent>
            <ul className="space-y-1.5 text-xs text-gray-700 dark:text-gray-300">
              <li className="flex items-start gap-1.5">
                <span className="text-blue-500 mt-0.5">•</span>
                <span>{t("highContrast")}</span>
              </li>
              <li className="flex items-start gap-1.5">
                <span className="text-blue-500 mt-0.5">•</span>
                <span>{t("rtlSupport")}</span>
              </li>
              <li className="flex items-start gap-1.5">
                <span className="text-blue-500 mt-0.5">•</span>
                <span>{t("autoLanguageDetectionFeature")}</span>
              </li>
              <li className="flex items-start gap-1.5">
                <span className="text-blue-500 mt-0.5">•</span>
                <span>{t("digitByDigit")}</span>
              </li>
            </ul>
          </CardContent>
        </Card>
      </main>
    </div>
  );
}