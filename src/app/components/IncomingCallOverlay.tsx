import { useEffect, useState } from "react";
import { X, Phone, Volume2 } from "lucide-react";
import { motion } from "motion/react";
import { Button } from "./ui/button";
import { useLanguage } from "../contexts/LanguageContext";

interface IncomingCallOverlayProps {
  callerName: string;
  callerNumber: string;
  callerPhoto: string;
  language: "en" | "ar";
  onDismiss: () => void;
}

export default function IncomingCallOverlay({
  callerName,
  callerNumber,
  callerPhoto,
  language,
  onDismiss,
}: IncomingCallOverlayProps) {
  const { t } = useLanguage();
  const [announcement, setAnnouncement] = useState("");
  const [fontSize, setFontSize] = useState(60);
  const [imageMode, setImageMode] = useState<"circle" | "fullscreen">("circle");
  const [circleSize, setCircleSize] = useState(130);

  useEffect(() => {
    // Load display settings
    const savedFontSize = localStorage.getItem("smartcall_fontSize");
    const savedImageMode = localStorage.getItem("smartcall_imageMode");
    const savedCircleSize = localStorage.getItem("smartcall_circleSize");

    if (savedFontSize) setFontSize(parseInt(savedFontSize));
    if (savedImageMode) setImageMode(savedImageMode as "circle" | "fullscreen");
    if (savedCircleSize) setCircleSize(parseInt(savedCircleSize));

    // Build announcement text
    const isArabic = /[\u0600-\u06FF]/.test(callerName);
    const isNumberOnly = /^\+?[\d\s-]+$/.test(callerName);

    let announcementText = "";
    if (isNumberOnly) {
      const digits = callerName.replace(/\D/g, "").split("");
      announcementText = `${t("incomingCallFromNumber")} ${digits.join(", ")}`;
    } else {
      announcementText = `${t("incomingCallFrom")} ${callerName}`;
    }

    setAnnouncement(announcementText);

    // Speak announcement using Web Speech API
    if ("speechSynthesis" in window) {
      window.speechSynthesis.cancel();

      const savedPitch = localStorage.getItem("smartcall_pitch");
      const savedRate = localStorage.getItem("smartcall_rate");

      const utterance = new SpeechSynthesisUtterance(announcementText);
      utterance.pitch = savedPitch ? parseFloat(savedPitch) : 1.0;
      utterance.rate = savedRate ? parseFloat(savedRate) : 1.0;
      utterance.volume = 1;
      utterance.lang = isArabic ? "ar-SA" : "en-US";

      // Try to find a matching voice
      const voices = window.speechSynthesis.getVoices();
      const targetLang = isArabic ? "ar" : "en";
      const matchingVoice = voices.find((v) => v.lang.startsWith(targetLang));
      if (matchingVoice) utterance.voice = matchingVoice;

      window.speechSynthesis.speak(utterance);
    }

    // Auto dismiss after 8 seconds (longer to allow speech to finish)
    const timer = setTimeout(onDismiss, 8000);
    return () => {
      clearTimeout(timer);
      if ("speechSynthesis" in window) {
        window.speechSynthesis.cancel();
      }
    };
  }, [callerName, onDismiss]);

  const isRTL = language === "ar" || /[\u0600-\u06FF]/.test(callerName);

  return (
    <motion.div
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      exit={{ opacity: 0 }}
      className={`fixed inset-0 z-50 flex items-center justify-center backdrop-blur-sm px-4 ${
        imageMode === "fullscreen" ? "bg-black/80" : "bg-black/95"
      }`}
      onClick={onDismiss}
    >
      {/* Fullscreen Background Image */}
      {imageMode === "fullscreen" && (
        <div
          className="absolute inset-0 bg-cover bg-center opacity-40 blur-md"
          style={{ backgroundImage: `url(${callerPhoto})` }}
        />
      )}

      <div className="relative w-full max-w-sm z-10" onClick={(e) => e.stopPropagation()}>
        {/* Close Button */}
        <Button
          variant="ghost"
          size="icon"
          onClick={onDismiss}
          className="absolute -top-2 right-0 text-white hover:bg-white/20 z-10 h-8 w-8"
        >
          <X className="w-5 h-5" />
        </Button>

        {/* Incoming Call Animation */}
        <motion.div
          initial={{ scale: 0.9, opacity: 0 }}
          animate={{ scale: 1, opacity: 1 }}
          transition={{ duration: 0.3 }}
          className="text-center"
        >
          {/* Animated Call Icon */}
          <motion.div
            animate={{ rotate: [0, 15, -15, 0] }}
            transition={{ duration: 1, repeat: Infinity }}
            className="w-12 h-12 bg-green-500 rounded-full flex items-center justify-center mx-auto mb-4"
          >
            <Phone className="w-6 h-6 text-white" />
          </motion.div>

          {/* Caller Photo - Circle Mode */}
          {imageMode === "circle" && (
            <motion.div
              animate={{ scale: [1, 1.03, 1] }}
              transition={{ duration: 2, repeat: Infinity }}
              className="relative inline-block mb-4"
            >
              <div className="absolute inset-0 bg-gradient-to-br from-blue-500 to-purple-500 rounded-full blur-xl opacity-40 animate-pulse" />
              <img
                src={callerPhoto}
                alt={callerName}
                className="relative rounded-full object-cover border-4 border-white shadow-2xl"
                style={{ width: `${circleSize}px`, height: `${circleSize}px` }}
              />
            </motion.div>
          )}

          {/* Caller Name - Large Font */}
          <motion.h1
            initial={{ y: 10, opacity: 0 }}
            animate={{ y: 0, opacity: 1 }}
            transition={{ delay: 0.2 }}
            className="text-white font-bold mb-2 leading-tight px-2 text-center"
            style={{ fontSize: `${fontSize * 0.45}px` }}
            dir={isRTL ? "rtl" : "ltr"}
          >
            {callerName}
          </motion.h1>

          {/* Caller Number */}
          <motion.p
            initial={{ y: 10, opacity: 0 }}
            animate={{ y: 0, opacity: 1 }}
            transition={{ delay: 0.3 }}
            className="text-gray-300 text-base mb-4 text-center px-2"
          >
            {callerNumber}
          </motion.p>

          {/* TTS Announcement Display */}
          <motion.div
            initial={{ y: 10, opacity: 0 }}
            animate={{ y: 0, opacity: 1 }}
            transition={{ delay: 0.4 }}
            className="bg-white/10 backdrop-blur-md rounded-xl p-4 border border-white/20"
          >
            <div className="flex items-center gap-2 justify-center mb-2">
              <motion.div
                animate={{ scale: [1, 1.2, 1] }}
                transition={{ duration: 1, repeat: Infinity }}
              >
                <Volume2 className="w-5 h-5 text-green-400" />
              </motion.div>
              <span className="text-xs font-medium text-gray-300 uppercase tracking-wide">
                {t("announcing")}
              </span>
            </div>
            <p className="text-white text-sm font-medium leading-snug" dir={isRTL ? "rtl" : "ltr"}>
              "{announcement}"
            </p>
          </motion.div>

          {/* Language Indicator */}
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.5 }}
            className="mt-3 text-xs text-gray-400"
          >
            {t("ttsLocale")} {language === "ar" ? "Arabic (العربية)" : "English"}
          </motion.div>

          {/* Action Buttons */}
          <motion.div
            initial={{ y: 10, opacity: 0 }}
            animate={{ y: 0, opacity: 1 }}
            transition={{ delay: 0.6 }}
            className="flex gap-3 mt-6"
          >
            <Button
              onClick={onDismiss}
              className="flex-1 bg-red-500 hover:bg-red-600 text-white h-11 text-sm"
            >
              <X className="w-4 h-4 mr-1.5" />
              {t("dismiss")}
            </Button>
          </motion.div>

          {/* Demo Note */}
          <p className="text-[10px] text-gray-500 mt-3">
            {t("overlayNote")}
          </p>
        </motion.div>
      </div>
    </motion.div>
  );
}