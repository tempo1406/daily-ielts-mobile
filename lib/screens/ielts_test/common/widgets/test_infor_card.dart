import 'package:flutter/material.dart';

class TestInfoCard extends StatelessWidget {
  final int questionCount;
  final int duration;
  final int sectionCount;

  const TestInfoCard({
    super.key,
    required this.questionCount,
    required this.duration,
    required this.sectionCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildInfoColumn('Questions', questionCount.toString()),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          _buildInfoColumn('Duration', '$duration mins'),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          _buildInfoColumn('Sections', sectionCount.toString()),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
