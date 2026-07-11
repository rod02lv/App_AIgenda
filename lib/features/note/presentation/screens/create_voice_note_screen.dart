// lib/features/note/presentation/screens/create_voice_note_screen.dart
//
// Matches "Create Voice note" mockup: live timer, animated waveform from
// real microphone amplitude, Delete / Pause / Stop / Resume controls, and
// a Save Recording button.
//
// UPDATED — confirmed against the real backend (NoteRequestValidator.cs):
// a Voice note IS persisted end-to-end now. The API requires the audio as
// an `Assets[0]` multipart file with AssetType='Audio', and — importantly —
// ONLY accepts .mp3/.wav (audio/mpeg, audio/wav, audio/x-wav), max 25MB.
// That's why recording uses `AudioEncoder.wav` below instead of the
// default AAC/.m4a — an .m4a upload would be rejected by the API with
// `UnsupportedMediaFormat`.
//
// `Voice.TranscriptText` is optional on the backend (likely meant to be
// filled by a server-side transcription pipeline), so it's left blank here
// rather than faking a transcript client-side.
//
// Package used: `record` (mic capture + amplitude stream) and
// `path_provider` (temp file path). Add to pubspec.yaml:
//   record: ^5.2.0
//   path_provider: ^2.1.0

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../logic/note_cubit/note_cubit.dart';
import '../note_ui_types.dart';

class CreateVoiceNoteScreen extends StatefulWidget {
   CreateVoiceNoteScreen({
    super.key,
    required this.workspaceId,
    required this.spaceId,
    this.accentColor = const Color(0xFF6C5CE7),
  });

  final int workspaceId;
  final String spaceId;

  /// The space's real accent color — defaults to this package's original
  /// hardcoded chrome purple so the screen still works standalone.
  final Color accentColor;

  @override
  State<CreateVoiceNoteScreen> createState() => _CreateVoiceNoteScreenState();
}

enum _RecState { starting, recording, paused, stopped }

class _CreateVoiceNoteScreenState extends State<CreateVoiceNoteScreen> with SingleTickerProviderStateMixin {
  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Amplitude>? _ampSub;
  Timer? _ticker;

  _RecState _state = _RecState.starting;
  int _seconds = 0;
  String? _filePath;
  bool _saving = false;
  final List<double> _amps = List.filled(28, 0.05);

  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _startRecording();
  }

  @override
  void dispose() {
    _ampSub?.cancel();
    _ticker?.cancel();
    _pulseController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.ntMicrophonePermissionRequired)),
        );
        Navigator.of(context).pop();
      }
      return;
    }

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/voice_note_${DateTime.now().millisecondsSinceEpoch}.wav';

    // WAV, not the package's default AAC — the backend only accepts
    // .mp3/.wav (see file header).
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.wav), path: path);

    _ampSub = _recorder.onAmplitudeChanged(const Duration(milliseconds: 180)).listen((amp) {
      setState(() {
        _amps.removeAt(0);
        _amps.add(_normalizeDb(amp.current));
      });
    });

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_state == _RecState.recording) setState(() => _seconds++);
    });

    if (mounted) {
      setState(() {
        _filePath = path;
        _state = _RecState.recording;
      });
    }
  }

  double _normalizeDb(double db) {
    // Typical mic dBFS silence ~ -50/-60, loud speech ~ -5/0. Clamp+scale
    // to a 0..1 bar height purely for the visual waveform.
    final v = ((db + 55) / 55).clamp(0.0, 1.0);
    return 0.05 + v * 0.95;
  }

  Future<void> _pause() async {
    await _recorder.pause();
    setState(() => _state = _RecState.paused);
  }

  Future<void> _resume() async {
    await _recorder.resume();
    setState(() => _state = _RecState.recording);
  }

  Future<void> _stop() async {
    final path = await _recorder.stop();
    _ticker?.cancel();
    await _ampSub?.cancel();
    setState(() {
      _state = _RecState.stopped;
      _filePath = path ?? _filePath;
    });
  }

  Future<void> _delete() async {
    if (_state == _RecState.recording || _state == _RecState.paused) {
      await _recorder.stop();
    }
    if (_filePath != null) {
      final f = File(_filePath!);
      if (await f.exists()) await f.delete();
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_state == _RecState.recording || _state == _RecState.paused) {
      await _stop();
    }
    if (_seconds == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.ntRecordBeforeSaving)),
      );
      return;
    }

    setState(() => _saving = true);
    final cubit = context.read<NoteCubit>();
    final title = 'Voice note – ${formatFullDate(DateTime.now())}';
    try {
      await cubit.createNoteAndReturn(
        workspaceId: widget.workspaceId,
        spaceId: widget.spaceId,
        title: title,
        type: NoteUiType.voice.backendType,
        audioFile: _filePath != null ? File(_filePath!) : null,
        audioDurationSeconds: _seconds,
      );

      if (mounted) {
        Navigator.of(context).pop(true);
      }

      if (_filePath != null) {
        final f = File(_filePath!);
        if (await f.exists()) await f.delete();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${AppStrings.ntCouldNotSaveNote}: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String get _timerLabel {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final color = NoteUiType.voice.color;
    final isRecording = _state == _RecState.recording;
    final isPaused = _state == _RecState.paused;
    final isStopped = _state == _RecState.stopped;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: widget.accentColor.withOpacity(0.12), shape: BoxShape.circle),
            child: Icon(Icons.arrow_back, size: 18, color: widget.accentColor),
          ),
          onPressed: _delete,
        ),
        title: Text(NoteUiType.voice.createScreenTitle, style: const TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final scale = isRecording ? 1 + (_pulseController.value * 0.18) : 1.0;
                return Container(
                  width: 190,
                  height: 190,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color.withOpacity(0.08), shape: BoxShape.circle),
                  child: Transform.scale(scale: scale, child: child),
                );
              },
              child: Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(isStopped ? Icons.check_rounded : Icons.mic_rounded, color: Colors.white, size: 44),
              ),
            ),
            const SizedBox(height: 28),
            Text(_timerLabel, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 18),
            SizedBox(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final a in _amps)
                    Container(
                      width: 3.5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      height: 6 + (a * 34),
                      decoration: BoxDecoration(color: color.withOpacity(0.55), borderRadius: BorderRadius.circular(4)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              switch (_state) {
                _RecState.starting => 'PREPARING…',
                _RecState.recording => 'LISTENING TO YOUR THOUGHTS…',
                _RecState.paused => 'PAUSED',
                _RecState.stopped => 'RECORDING FINISHED',
              },
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFF9A9AAE)),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ControlButton(
                    icon: Icons.delete_outline,
                    label: AppStrings.ntDelete,
                    color: Colors.redAccent,
                    filled: false,
                    onTap: _delete,
                  ),
                  _ControlButton(
                    icon: Icons.pause_rounded,
                    label: AppStrings.ntPause,
                    color: const Color(0xFF6B6B80),
                    filled: false,
                    onTap: isRecording ? _pause : null,
                  ),
                  _ControlButton(
                    icon: Icons.stop_rounded,
                    label: AppStrings.ntStop,
                    color: color,
                    filled: true,
                    onTap: (isRecording || isPaused) ? _stop : null,
                  ),
                  _ControlButton(
                    icon: Icons.play_arrow_rounded,
                    label: AppStrings.ntResume,
                    color: const Color(0xFF6B6B80),
                    filled: false,
                    onTap: isPaused ? _resume : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  icon: _saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save_rounded),
                  label: Text(_saving ? AppStrings.ntSavingEllipsis : AppStrings.ntSaveRecording, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final displayColor = disabled ? const Color(0xFFD0D0DE) : color;
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: filled ? 62 : 52,
            height: filled ? 62 : 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled && !disabled ? displayColor : Colors.transparent,
              border: filled ? null : Border.all(color: displayColor, width: 1.5),
            ),
            child: Icon(icon, color: filled && !disabled ? Colors.white : displayColor, size: filled ? 28 : 22),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 12.5, color: displayColor, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
