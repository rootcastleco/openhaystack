import 'package:flutter/material.dart';
import '../models/tracker.dart';
import 'package:flutter_animate/flutter_animate.dart';

class TrackerCard extends StatelessWidget {
  final Tracker tracker;
  final VoidCallback? onTap;

  const TrackerCard({
    super.key,
    required this.tracker,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final timeDiff = tracker.lastSeen != null
        ? DateTime.now().difference(tracker.lastSeen!)
        : null;
    String lastSeenText = 'Konum bekleniyor...';
    if (timeDiff != null) {
      if (timeDiff.inMinutes < 1) {
        lastSeenText = 'Şimdi';
      } else if (timeDiff.inMinutes < 60) {
        lastSeenText = '${timeDiff.inMinutes} dk önce';
      } else if (timeDiff.inHours < 24) {
        lastSeenText = '${timeDiff.inHours} saat önce';
      } else {
        lastSeenText = '${timeDiff.inDays} gün önce';
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A2634),
                  const Color(0xFF152230),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: tracker.isOnline
                    ? const Color(0xFF00E676).withOpacity(0.3)
                    : Colors.grey.withOpacity(0.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: tracker.isOnline
                      ? const Color(0xFF00E676).withOpacity(0.1)
                      : Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: tracker.isOnline
                          ? [
                              const Color(0xFF00E676),
                              const Color(0xFF00B0FF),
                            ]
                          : [
                              Colors.grey[700]!,
                              Colors.grey[800]!,
                            ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      tracker.type.icon,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .shimmer(
                      duration: 2.seconds,
                      color: tracker.isOnline
                          ? Colors.white.withOpacity(0.1)
                          : Colors.transparent,
                    ),
                const SizedBox(width: 16),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tracker.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: tracker.isOnline
                                  ? const Color(0xFF00E676).withOpacity(0.2)
                                  : Colors.orange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: tracker.isOnline
                                        ? const Color(0xFF00E676)
                                        : Colors.orange,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  tracker.isOnline ? 'Aktif' : 'Bekleniyor',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: tracker.isOnline
                                        ? const Color(0xFF00E676)
                                        : Colors.orange,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tracker.type.displayName,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildInfoChip(
                            Icons.access_time,
                            lastSeenText,
                            context,
                          ),
                          if (tracker.latitude != null) ...[
                            const SizedBox(width: 12),
                            _buildInfoChip(
                              Icons.location_on,
                              'Konum var',
                              context,
                              isHighlight: true,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, BuildContext context, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlight 
            ? const Color(0xFF00E676).withOpacity(0.1)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: isHighlight 
            ? Border.all(color: const Color(0xFF00E676).withOpacity(0.3))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon, 
            size: 14, 
            color: isHighlight ? const Color(0xFF00E676) : Colors.grey[400],
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isHighlight ? const Color(0xFF00E676) : Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }
}
