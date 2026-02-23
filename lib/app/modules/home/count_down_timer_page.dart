import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';

import 'home_view_model.dart';

class CountDownTimerPage extends StatefulWidget {
  const CountDownTimerPage({super.key});

  @override
  CountDownTimerPageState createState() => CountDownTimerPageState();
}

class CountDownTimerPageState extends State<CountDownTimerPage> {
  final StopWatchTimer _stopWatchTimer = StopWatchTimer(
    mode: StopWatchMode.countDown,
    presetMillisecond: StopWatchTimer.getMilliSecFromMinute(0),
    onChange: (value) => debugPrint('onChange $value'),
    onChangeRawSecond: (value) => debugPrint('onChangeRawSecond $value'),
    onChangeRawMinute: (value) => debugPrint('onChangeRawMinute $value'),
    onStopped: () {
      debugPrint('onStopped');
    },
    onEnded: () {
      debugPrint('onEnded');
    },
  );

  final _minuteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _stopWatchTimer.rawTime.listen(
      (value) =>
          debugPrint('rawTime $value ${StopWatchTimer.getDisplayTime(value)}'),
    );
  }

  @override
  Future<void> dispose() async {
    super.dispose();
    await _stopWatchTimer.dispose();
    _minuteController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewModel = context.watch<HomeViewModel>();
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: colorScheme.outline),
    );

    return Container(
      height: 160,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onLongPress: () => viewModel.divideList(),
                child: StreamBuilder<int>(
                  stream: _stopWatchTimer.rawTime,
                  initialData: _stopWatchTimer.rawTime.value,
                  builder: (context, snap) {
                    final value = snap.data!;
                    final displayTime = StopWatchTimer.getDisplayTime(
                      value,
                      hours: false,
                    );
                    return Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        displayTime,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                          fontSize: 35,
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: MediaQuery.sizeOf(context).width / 2.5,
                child: TextFormField(
                  controller: _minuteController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Digite os minutos',
                    hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                    border: inputBorder,
                    enabledBorder: inputBorder,
                    focusedBorder: inputBorder.copyWith(
                      borderSide: BorderSide(
                        color: colorScheme.primary,
                        width: 2,
                      ),
                    ),
                    errorBorder: inputBorder,
                    disabledBorder: inputBorder,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () {
                  final minutes = int.tryParse(_minuteController.text);
                  if (minutes != null) {
                    _stopWatchTimer.onResetTimer();
                    _stopWatchTimer.setPresetMinuteTime(minutes);
                    _stopWatchTimer.onStartTimer();
                    _minuteController.clear();
                  }
                  if (minutes == null) {
                    _stopWatchTimer.onStartTimer();
                  }
                  FocusScope.of(context).unfocus();
                },
                icon: const Icon(Icons.play_arrow, size: 20),
                label: const Text(
                  'Start',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _stopWatchTimer.onStopTimer,
                icon: const Icon(Icons.stop, size: 20),
                label: const Text(
                  'Stop',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _stopWatchTimer.onResetTimer,
                icon: const Icon(Icons.restart_alt, size: 20),
                label: const Text(
                  'Reset',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _stopWatchTimer.clearPresetTime(),
                icon: const Icon(Icons.restore, size: 20),
                label: const Text(
                  'Zerar',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
