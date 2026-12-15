import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase();
    final (Color fg, Color bg, String label) = switch (normalized) {
      'approved' => (
          const Color(0xFF047857),
          const Color(0xFFECFDF5),
          'Approved',
        ),
      'rejected' => (
          const Color(0xFFB91C1C),
          const Color(0xFFFEF2F2),
          'Rejected',
        ),
      'pending' => (
          const Color(0xFFB45309),
          const Color(0xFFFFFBEB),
          'Pending Review',
        ),
      'contacted' => (
          const Color(0xFF1D4ED8),
          const Color(0xFFEFF6FF),
          'Contacted',
        ),
      'quoted' => (
          const Color(0xFF6D28D9),
          const Color(0xFFF5F3FF),
          'Quoted',
        ),
      'closed' => (
          const Color(0xFF4B5563),
          const Color(0xFFF3F4F6),
          'Closed',
        ),
      _ => (
          const Color(0xFF4F46E5),
          const Color(0xFFEEF2FF),
          'New',
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
