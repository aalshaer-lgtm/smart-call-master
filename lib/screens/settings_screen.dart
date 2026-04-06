import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/tts_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade50, Colors.indigo.shade100],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        provider.language == 'ar'
                            ? Icons.arrow_forward
                            : Icons.arrow_back,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.t('settings'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          provider.t('customizeVoiceDisplay'),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildLanguageCard(provider),
                    const SizedBox(height: 12),
                    _buildVoiceCard(provider),
                    const SizedBox(height: 12),
                    _buildDisplayCard(provider),
                    const SizedBox(height: 12),
                    _buildAccessibilityCard(provider),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageCard(AppProvider provider) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.indigo.shade200, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.language, color: Colors.indigo.shade500, size: 22),
                const SizedBox(width: 8),
                Text(
                  provider.t('appLanguage'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              provider.t('appLanguageDesc'),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _langButton(
                    provider,
                    'en',
                    '🇬🇧',
                    provider.t('english'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _langButton(
                    provider,
                    'ar',
                    '🇸🇦',
                    provider.t('arabic'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _langButton(AppProvider provider, String lang, String flag, String label) {
    final selected = provider.language == lang;
    return OutlinedButton(
      onPressed: () => provider.setLanguage(lang),
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? Colors.indigo.shade600 : null,
        foregroundColor: selected ? Colors.white : null,
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(
          color: selected ? Colors.indigo.shade600 : Colors.grey.shade300,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Column(
        children: [
          Text(flag, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildVoiceCard(AppProvider provider) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.volume_up, color: Colors.blue.shade500, size: 22),
                const SizedBox(width: 8),
                Text(
                  provider.t('voiceSettings'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              provider.t('voiceSettingsDesc'),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),

            // Pitch
            _buildSliderRow(
              label: provider.t('voicePitch'),
              value: provider.voicePitch,
              min: 0.5,
              max: 2.0,
              displayValue: '${provider.voicePitch.toStringAsFixed(1)}x',
              labels: [provider.t('lower'), provider.t('normal'), provider.t('higher')],
              onChanged: (v) => provider.setVoicePitch(v),
            ),
            Text(
              provider.t('voicePitchDesc'),
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 16),

            // Rate
            _buildSliderRow(
              label: provider.t('speechRate'),
              value: provider.speechRate,
              min: 0.1,
              max: 1.0,
              displayValue: '${provider.speechRate.toStringAsFixed(1)}x',
              labels: [provider.t('slower'), provider.t('normal'), provider.t('faster')],
              onChanged: (v) => provider.setSpeechRate(v),
              icon: Icons.speed,
            ),
            Text(
              provider.t('speechRateDesc'),
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 16),

            const Divider(),
            const SizedBox(height: 8),

            // Test button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  TtsService().testVoice(
                    language: provider.language,
                    pitch: provider.voicePitch,
                    rate: provider.speechRate,
                  );
                },
                icon: const Icon(Icons.volume_up, size: 18),
                label: Text(
                  provider.t('testVoiceSettings'),
                  style: const TextStyle(fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    required String displayValue,
    required List<String> labels,
    required ValueChanged<double> onChanged,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: Colors.grey.shade700),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                displayValue,
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: ((max - min) / 0.1).round(),
          onChanged: onChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: labels
              .map((l) => Text(
                    l,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildDisplayCard(AppProvider provider) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.text_fields, color: Colors.purple.shade500, size: 22),
                const SizedBox(width: 8),
                Text(
                  provider.t('displaySettings'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              provider.t('displaySettingsDesc'),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),

            // Font size
            _buildSliderRow(
              label: provider.t('callerNameFontSize'),
              value: provider.fontSize,
              min: 35,
              max: 70,
              displayValue: '${provider.fontSize.round()}sp',
              labels: [provider.t('small'), provider.t('medium'), provider.t('large')],
              onChanged: (v) => provider.setFontSize(v),
            ),
            const SizedBox(height: 16),

            // Image mode
            Text(
              provider.t('imageDisplayMode'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _modeButton(provider, 'circle', Icons.circle_outlined,
                      provider.t('circle')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _modeButton(provider, 'fullscreen', Icons.fullscreen,
                      provider.t('fullScreen')),
                ),
              ],
            ),

            if (provider.imageMode == 'circle') ...[
              const SizedBox(height: 16),
              _buildSliderRow(
                label: provider.t('circleSize'),
                value: provider.circleSize,
                min: 80,
                max: 200,
                displayValue: '${provider.circleSize.round()}px',
                labels: ['${provider.t('small')} (80)', '${provider.t('large')} (200)'],
                onChanged: (v) => provider.setCircleSize(v),
              ),
            ],

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),

            // Preview
            Text(
              provider.t('preview'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 200),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.grey.shade800, Colors.grey.shade900],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  if (provider.imageMode == 'circle')
                    Container(
                      width: provider.circleSize * 0.6,
                      height: provider.circleSize * 0.6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade700,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(
                        Icons.person,
                        color: Colors.grey.shade500,
                        size: provider.circleSize * 0.3,
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    'Ahmed Hassan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: provider.fontSize * 0.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '+966 50 123 4567',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeButton(
      AppProvider provider, String mode, IconData icon, String label) {
    final selected = provider.imageMode == mode;
    return OutlinedButton(
      onPressed: () => provider.setImageMode(mode),
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? Colors.indigo.shade600 : null,
        foregroundColor: selected ? Colors.white : null,
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(
          color: selected ? Colors.indigo.shade600 : Colors.grey.shade300,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildAccessibilityCard(AppProvider provider) {
    final items = [
      (Icons.contrast, provider.t('highContrast')),
      (Icons.format_textdirection_r_to_l, provider.t('rtlSupport')),
      (Icons.translate, provider.t('autoLangFeature')),
      (Icons.dialpad, provider.t('digitByDigit')),
    ];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.blue.shade200, width: 2),
      ),
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              provider.t('accessibilityFeatures'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(item.$1, size: 16, color: Colors.blue.shade600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
