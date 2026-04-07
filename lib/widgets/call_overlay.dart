import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/app_provider.dart';

/// Full-screen InCallScreen — primary call UI when app is Default Dialer.
/// Shows caller info, answer/reject for incoming, end/mute/speaker for active.
class CallOverlay extends StatefulWidget {
  const CallOverlay({super.key});

  @override
  State<CallOverlay> createState() => _CallOverlayState();
}

class _CallOverlayState extends State<CallOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _showKeypad = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final name = provider.callerName ?? provider.callerNumber;
    final number = provider.callerNumber;
    final photoUri = provider.callerPhotoUri;
    final fontSize = provider.fontSize;
    final circleSize = provider.circleSize;
    final isOutgoing = provider.callType == CallType.outgoing;
    final callState = provider.callState;

    // Color scheme based on direction
    final accentColor = isOutgoing ? Colors.blue : Colors.green;
    final directionIcon = isOutgoing ? Icons.call_made : Icons.call_received;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Material(
            color: Colors.black.withValues(alpha: 0.95),
            child: SafeArea(
              child: SizedBox.expand(
                child: Column(
                  children: [
                    const SizedBox(height: 24),

                    // Direction badge
                    _buildDirectionBadge(provider, callState, isOutgoing, accentColor, directionIcon),
                    const SizedBox(height: 16),

                    // Caller photo
                    _buildCirclePhoto(photoUri, circleSize, accentColor),
                    const SizedBox(height: 20),

                    // Caller name
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Caller number
                    Text(
                      number,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Call state indicator
                    _buildCallStateIndicator(provider, callState, isOutgoing, accentColor),

                    const Spacer(),

                    // Keypad (if shown)
                    if (_showKeypad && callState == CallState.active)
                      _buildKeypad(provider),

                    // In-call controls (mute, speaker, hold, keypad) for active calls
                    if (callState == CallState.active)
                      _buildInCallControls(provider),

                    const SizedBox(height: 16),

                    // Action buttons based on call state
                    _buildActionButtons(provider, callState, isOutgoing, accentColor),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDirectionBadge(
    AppProvider provider,
    CallState callState,
    bool isOutgoing,
    MaterialColor accentColor,
    IconData icon,
  ) {
    String label;
    if (callState == CallState.active) {
      label = provider.t('callActive');
    } else if (isOutgoing) {
      label = provider.t('outgoingCall');
    } else {
      label = provider.t('incomingCall');
    }

    final badgeColor = callState == CallState.active ? Colors.green : accentColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            callState == CallState.active ? Icons.call : icon,
            color: badgeColor.shade300,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: badgeColor.shade300,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCirclePhoto(String? photoUri, double size, MaterialColor accentColor) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.4),
            blurRadius: 30,
            spreadRadius: 8,
          ),
        ],
      ),
      child: ClipOval(
        child: photoUri != null && photoUri.startsWith('http')
            ? CachedNetworkImage(
                imageUrl: photoUri,
                fit: BoxFit.cover,
                placeholder: (_, __) => _buildPlaceholderIcon(size),
                errorWidget: (_, __, ___) => _buildPlaceholderIcon(size),
              )
            : _buildPlaceholderIcon(size),
      ),
    );
  }

  Widget _buildPlaceholderIcon(double size) {
    return Container(
      color: Colors.grey.shade800,
      child: Icon(Icons.person, size: size * 0.5, color: Colors.grey.shade500),
    );
  }

  Widget _buildCallStateIndicator(
    AppProvider provider,
    CallState callState,
    bool isOutgoing,
    MaterialColor accentColor,
  ) {
    String text;
    switch (callState) {
      case CallState.ringing:
        text = provider.t('incomingCallFrom');
        break;
      case CallState.dialing:
        text = provider.t('callingContact');
        break;
      case CallState.active:
        text = provider.t('callConnected');
        break;
      case CallState.idle:
        text = '';
        break;
    }

    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            callState == CallState.active ? Icons.call : Icons.volume_up,
            color: accentColor.shade400,
            size: 20,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '$text ${provider.callerName ?? provider.callerNumber}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInCallControls(AppProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: provider.isMuted ? Icons.mic_off : Icons.mic,
            label: provider.t('mute'),
            isActive: provider.isMuted,
            onTap: () => provider.toggleMute(),
          ),
          _buildControlButton(
            icon: provider.isSpeakerOn ? Icons.volume_up : Icons.volume_down,
            label: provider.t('speaker'),
            isActive: provider.isSpeakerOn,
            onTap: () => provider.toggleSpeaker(),
          ),
          _buildControlButton(
            icon: provider.isOnHold ? Icons.play_arrow : Icons.pause,
            label: provider.t('hold'),
            isActive: provider.isOnHold,
            onTap: () => provider.toggleHold(),
          ),
          _buildControlButton(
            icon: Icons.dialpad,
            label: provider.t('keypad'),
            isActive: _showKeypad,
            onTap: () => setState(() => _showKeypad = !_showKeypad),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? Colors.white.withValues(alpha: 0.3)
                  : Colors.white.withValues(alpha: 0.1),
              border: Border.all(
                color: isActive
                    ? Colors.white.withValues(alpha: 0.6)
                    : Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.8),
              size: 26,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad(AppProvider provider) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['*', '0', '#'],
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 48, vertical: 8),
      child: Column(
        children: keys.map((row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((digit) {
              return GestureDetector(
                onTap: () => provider.sendDtmf(digit),
                child: Container(
                  width: 64,
                  height: 52,
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      digit,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionButtons(
    AppProvider provider,
    CallState callState,
    bool isOutgoing,
    MaterialColor accentColor,
  ) {
    // Incoming ringing — show Answer + Reject
    if (callState == CallState.ringing && !isOutgoing) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Reject
          _buildRoundActionButton(
            icon: Icons.call_end,
            color: Colors.red.shade600,
            label: provider.t('reject'),
            onTap: () => provider.rejectCall(),
            size: 70,
          ),
          // Answer
          _buildRoundActionButton(
            icon: Icons.call,
            color: Colors.green.shade600,
            label: provider.t('answer'),
            onTap: () => provider.answerCall(),
            size: 70,
          ),
        ],
      );
    }

    // Active call or outgoing dialing — show End Call
    if (callState == CallState.active || callState == CallState.dialing) {
      return _buildRoundActionButton(
        icon: Icons.call_end,
        color: Colors.red.shade600,
        label: provider.t('endCall'),
        onTap: () => provider.endCall(),
        size: 70,
      );
    }

    // Fallback — dismiss button
    return ElevatedButton.icon(
      onPressed: () => provider.dismissCallOverlay(),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red.shade600,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      icon: const Icon(Icons.close, size: 20),
      label: Text(
        provider.t('dismiss'),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildRoundActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
    double size = 64,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: size * 0.45),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
