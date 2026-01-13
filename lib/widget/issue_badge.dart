import 'package:flutter/material.dart';

class IssuesBadge extends StatelessWidget {
  final int issueCount;

  const IssuesBadge({
    super.key,
    required this.issueCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.red[600],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 10,
            backgroundColor: Colors.white,
            child: Text(
              'N',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF0844),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$issueCount Issues',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.close, color: Colors.white, size: 16),
        ],
      ),
    );
  }
}