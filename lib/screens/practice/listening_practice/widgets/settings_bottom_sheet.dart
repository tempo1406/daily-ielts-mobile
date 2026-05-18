import 'package:flutter/material.dart';

class SettingsBottomSheet extends StatefulWidget {
  final int autoReplayCount;
  final int timeBetweenRepeat;
  final double textSize;
  final bool showNextWordHint;
  final ValueChanged<int> onAutoReplayCountChanged;
  final ValueChanged<int> onTimeBetweenRepeatChanged;
  final ValueChanged<double> onTextSizeChanged;
  final ValueChanged<bool> onShowNextWordHintChanged;

  const SettingsBottomSheet({
    super.key,
    required this.autoReplayCount,
    required this.timeBetweenRepeat,
    required this.textSize,
    required this.showNextWordHint,
    required this.onAutoReplayCountChanged,
    required this.onTimeBetweenRepeatChanged,
    required this.onTextSizeChanged,
    required this.onShowNextWordHintChanged,
  });

  @override
  State<SettingsBottomSheet> createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<SettingsBottomSheet> {
  late int _autoReplayCount;
  late int _timeBetweenRepeat;
  late double _textSize;
  late bool _showNextWordHint;

  @override
  void initState() {
    super.initState();
    _autoReplayCount = widget.autoReplayCount;
    _timeBetweenRepeat = widget.timeBetweenRepeat;
    _textSize = widget.textSize;
    _showNextWordHint = widget.showNextWordHint;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          _AutoReplayCountSlider(
            value: _autoReplayCount,
            onChanged: (value) {
              setState(() {
                _autoReplayCount = value;
              });
              widget.onAutoReplayCountChanged(value);
            },
          ),
          const SizedBox(height: 16),
          _TimeBetweenRepeatSlider(
            value: _timeBetweenRepeat,
            onChanged: (value) {
              setState(() {
                _timeBetweenRepeat = value;
              });
              widget.onTimeBetweenRepeatChanged(value);
            },
          ),
          const SizedBox(height: 16),
          _TextSizeSlider(
            value: _textSize,
            onChanged: (value) {
              setState(() {
                _textSize = value;
              });
              widget.onTextSizeChanged(value);
            },
          ),
          const SizedBox(height: 16),
          _ShowNextWordHintSwitch(
            value: _showNextWordHint,
            onChanged: (value) {
              setState(() {
                _showNextWordHint = value;
              });
              widget.onShowNextWordHintChanged(value);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Settings',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

class _AutoReplayCountSlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _AutoReplayCountSlider({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Auto Replay Count',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: value.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: value.toString(),
                onChanged: (newValue) => onChanged(newValue.toInt()),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '$value',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimeBetweenRepeatSlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _TimeBetweenRepeatSlider({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Time Between Repeat (seconds)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: value.toDouble(),
                min: 0,
                max: 10,
                divisions: 10,
                label: value.toString(),
                onChanged: (newValue) => onChanged(newValue.toInt()),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '${value}s',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TextSizeSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _TextSizeSlider({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Text Size',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: value,
                min: 12,
                max: 24,
                divisions: 12,
                label: value.toInt().toString(),
                onChanged: onChanged,
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '${value.toInt()}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ShowNextWordHintSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ShowNextWordHintSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text(
        'Show Next Word Hint',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
    );
  }
}
