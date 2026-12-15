import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_midi_command/flutter_midi_command.dart';
import 'package:scoreflow/ui/theme/app_theme.dart';

class MidiSpikePage extends StatefulWidget {
  const MidiSpikePage({super.key});

  @override
  State<MidiSpikePage> createState() => _MidiSpikePageState();
}

class _MidiSpikePageState extends State<MidiSpikePage> {
  final MidiCommand _midi = MidiCommand();
  final List<MidiDevice> _devices = <MidiDevice>[];
  final List<String> _log = <String>[];

  StreamSubscription<MidiSetupChange>? _setupSub;
  StreamSubscription<MidiDataReceivedEvent>? _dataSub;
  MidiDevice? _connected;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // BLE is deliberately out of M0; native USB/network MIDI is enough to
    // verify the pedal path.
    _midi.configureTransportPolicy(
      const MidiTransportPolicy(
        excludedTransports: <MidiTransport>{MidiTransport.ble},
      ),
    );
    _setupSub = _midi.onMidiSetupChanged?.listen((_) {
      unawaited(_refresh());
    });
    _dataSub = _midi.onMidiDataReceived?.listen((event) {
      final bytes = event.message.data
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join(' ');
      setState(() {
        _log.insert(
          0,
          '${event.device.name}: ${event.message.runtimeType}  [$bytes]',
        );
        if (_log.length > 12) _log.removeLast();
      });
    });
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _setupSub?.cancel();
    _dataSub?.cancel();
    _midi.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final devices = await _midi.devices ?? const <MidiDevice>[];
      if (!mounted) return;
      setState(() {
        _devices
          ..clear()
          ..addAll(devices);
        final connectedDevices = devices.where((d) => d.connected);
        _connected = connectedDevices.isEmpty ? null : connectedDevices.first;
      });
    } on Object catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connect(MidiDevice device) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _midi.connectToDevice(
        device,
        awaitConnectionTimeout: const Duration(seconds: 5),
      );
      if (!mounted) return;
      setState(() => _connected = device);
    } on Object catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _refresh();
      }
    }
  }

  void _disconnect(MidiDevice device) {
    _midi.disconnectDevice(device);
    setState(() => _connected = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MIDI spike · M0'),
        actions: <Widget>[
          IconButton(
            tooltip: '重新扫描',
            onPressed: _busy ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Text(
            '验证 CoreMIDI / Android MIDI / WinMM 的设备发现、连接、断线与消息接收。'
            'M0 不接 BLE；USB 或系统 MIDI 设备即可。',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Icon(
                    _connected == null ? Icons.usb_off_outlined : Icons.usb,
                    color: _connected == null
                        ? AppColors.textMuted
                        : AppColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _connected == null
                          ? '未连接 MIDI 设备'
                          : '已连接：${_connected!.name}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  if (_busy)
                    const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.warning)),
          ],
          const SizedBox(height: 16),
          Text('设备', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_devices.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(
                '没有发现 MIDI 设备。插上 USB MIDI 踏板后点右上角刷新。',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ..._devices.map((device) {
              final connected =
                  device.connected || identical(device, _connected);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    connected ? Icons.check_circle : Icons.cable,
                    color: connected ? AppColors.accent : AppColors.textMuted,
                  ),
                  title: Text(device.name),
                  subtitle: Text(
                    '${device.type.name} · ${device.id} · ${device.connectionState.name}',
                  ),
                  trailing: connected
                      ? TextButton(
                          onPressed: () => _disconnect(device),
                          child: const Text('断开'),
                        )
                      : FilledButton(
                          onPressed: _busy ? null : () => _connect(device),
                          child: const Text('连接'),
                        ),
                ),
              );
            }),
          const SizedBox(height: 20),
          Text('收到消息', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_log.isEmpty)
            Text(
              '踩一下踏板，或发送 MIDI Note/CC。',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            ..._log.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  line,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
