import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/common/widgets/rewarded_ad_button.dart';

class AnswerInputCard extends StatelessWidget {
  final TextEditingController controller;
  final double textSize;
  final bool showHint;
  final List<String>? hints;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final VoidCallback getHint;

  const AnswerInputCard({
    super.key,
    required this.controller,
    required this.textSize,
    this.showHint = true,
    this.hints,
    this.onChanged,
    this.enabled = true,
    required this.getHint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Answer',
                style: TextStyle(
                  fontSize: textSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
              SizedBox(
                width: 40,
                height: 40,
                child: RewardedAdButton(
                  enabled: enabled,
                  onRewardEarned: getHint,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade50,
                    foregroundColor: Colors.amber.shade700,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: BorderSide(color: Colors.amber.shade200),
                    ),
                    elevation: 0,
                  ),
                  child: Icon(
                    Icons.lightbulb,
                    color: Colors.amber.shade700,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 4,
            enabled: enabled,
            style: TextStyle(fontSize: textSize),
            decoration: InputDecoration(
              hintText: 'Type what you hear...',
              hintStyle: TextStyle(
                fontSize: textSize - 2,
                color: Colors.grey.shade400,
              ),
              filled: true,
              fillColor: enabled ? Colors.grey.shade50 : Colors.grey.shade200,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColor,
                  width: 2,
                ),
              ),
            ),
            onChanged: onChanged,
          ),
          if (showHint && hints != null && hints!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _HintBox(hints: hints!, textSize: textSize),
            ),
        ],
      ),
    );
  }
}

class _HintBox extends StatelessWidget {
  final List<String> hints;
  final double textSize;

  const _HintBox({required this.hints, required this.textSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb, color: Colors.amber.shade700, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Hint: ${hints.join(", ")}',
              style: TextStyle(
                color: Colors.amber.shade800,
                fontSize: textSize - 2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
