import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/app_provider.dart';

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
    final imageMode = provider.imageMode;
    final circleSize = provider.circleSize;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Material(
            color: Colors.black.withValues(alpha: 0.92),
            child: SafeArea(
              child: SizedBox.expand(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Pulsing phone icon
                    _buildPhoneIcon(),
                    const SizedBox(height: 24),

                    // Caller photo
                    if (imageMode == 'circle')
                      _buildCirclePhoto(photoUri, circleSize),

                    const SizedBox(height: 20),

                    // Caller name — large bold font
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

                    const SizedBox(height: 24),

                    // Announcing indicator
                    _buildAnnouncingIndicator(provider),

                    const SizedBox(height: 32),

                    // Dismiss button
                    _buildDismissButton(provider),

                    const SizedBox(height: 16),

                    Text(
                      provider.t('announcing'),
                      style: TextStyle(
                        color: Colors.green.shade400,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhoneIcon() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -0.1, end: 0.1),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.green.shade500,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: const Icon(Icons.phone, color: Colors.white, size: 28),
          ),
        );
      },
    );
  }

  Widget _buildCirclePhoto(String? photoUri, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.4),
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

  Widget _buildAnnouncingIndicator(AppProvider provider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.volume_up, color: Colors.green.shade400, size: 22),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '${provider.t('incomingCallFrom')} ${provider.callerName ?? provider.callerNumber}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDismissButton(AppProvider provider) {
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
}
