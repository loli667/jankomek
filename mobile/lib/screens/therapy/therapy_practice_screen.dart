import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/therapy.dart';
import '../../providers/auth_provider.dart';
import '../../services/therapy_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/section_card.dart';

class TherapyPracticeScreen extends StatefulWidget {
  const TherapyPracticeScreen({super.key, required this.practice});

  final TherapyModel practice;

  @override
  State<TherapyPracticeScreen> createState() => _TherapyPracticeScreenState();
}

class _TherapyPracticeScreenState extends State<TherapyPracticeScreen> {
  final TextEditingController _notesController = TextEditingController();
  final TherapyService _service = TherapyService();

  Timer? _autosaveTimer;
  Timer? _countdownTimer;
  bool _loadingProgress = true;
  bool _saving = false;
  bool _completed = false;
  bool _hydrating = false;
  bool _hasUnsavedChanges = false;
  bool _allowPop = false;
  bool _timerRunning = false;
  int _currentStep = 0;
  late final int _totalSeconds;
  int _remainingSeconds = 0;
  DateTime? _lastSavedAt;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.practice.durationMinutes * 60;
    _remainingSeconds = _totalSeconds;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProgress());
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _countdownTimer?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  List<String> get _steps => widget.practice.steps
      .split('.')
      .map((step) => step.trim())
      .where((step) => step.isNotEmpty)
      .toList();

  int get _stepsCount => _steps.length;

  double get _progressValue {
    if (_stepsCount == 0) {
      return 0;
    }
    return (_completed ? _stepsCount : _currentStep) / _stepsCount;
  }

  double get _timerProgressValue {
    if (_totalSeconds <= 0) {
      return 0;
    }
    return ((_totalSeconds - _remainingSeconds) / _totalSeconds).clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final nextStepNumber = (_currentStep + 1).clamp(1, _stepsCount);

    return PopScope<Object?>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        await _flushAutosave();
        if (!mounted) {
          return;
        }
        setState(() => _allowPop = true);
        Navigator.of(context).pop(result);
      },
      child: AppScaffold(
        appBar: AppBar(
          title: Text(widget.practice.title),
        ),
        bottomPadding: 0,
        child: _loadingProgress
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.practice.description,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    _InfoChip(
                                      icon: Icons.schedule_outlined,
                                      label:
                                          '${widget.practice.durationMinutes} мин',
                                    ),
                                    const SizedBox(width: 8),
                                    _InfoChip(
                                      icon: Icons.flag_outlined,
                                      label: _completed
                                          ? 'Аяқталды'
                                          : _currentStep == 0
                                              ? 'Басталмаған'
                                              : 'Жалғасуда',
                                    ),
                                  ],
                                ),
                                if (widget.practice.recommendedReason !=
                                    null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    widget.practice.recommendedReason!,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SectionCard(
                            background: AppColors.backgroundSoft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.timer_outlined,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Тәжірибе таймері',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const Spacer(),
                                    if (_remainingSeconds == 0)
                                      const _TimerStatusBadge(
                                        label: 'Уақыт бітті',
                                        color: AppColors.success,
                                      )
                                    else if (_timerRunning)
                                      const _TimerStatusBadge(
                                        label: 'Жүріп тұр',
                                        color: AppColors.primary,
                                      )
                                    else
                                      const _TimerStatusBadge(
                                        label: 'Кідірді',
                                        color: AppColors.warningText,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  _formatDuration(_remainingSeconds),
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _remainingSeconds == 0
                                      ? 'Таймер аяқталды. Қаласаңыз, қайта іске қоса аласыз.'
                                      : _timerRunning
                                          ? 'Тәжірибе жүріп жатыр. Ыңғайлы кезде кідірте аласыз.'
                                          : 'Таймерді қосып, тәжірибені уақытпен орындаңыз.',
                                  style: const TextStyle(
                                    color: AppColors.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    minHeight: 10,
                                    value: _timerProgressValue,
                                    backgroundColor: AppColors.surfaceMuted,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: _saving
                                            ? null
                                            : _timerRunning
                                                ? _pauseTimer
                                                : _startTimer,
                                        icon: Icon(_timerRunning
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded),
                                        label: Text(_timerRunning
                                            ? 'Кідірту'
                                            : _remainingSeconds == 0
                                                ? 'Қайта бастау'
                                                : 'Бастау'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _saving ? null : _resetTimer,
                                        icon: const Icon(Icons.restart_alt),
                                        label: const Text('Қалпына келтіру'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Орындалу барысы',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${_completed ? _stepsCount : _currentStep}/$_stepsCount',
                                      style: const TextStyle(
                                        color: AppColors.mutedText,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    minHeight: 10,
                                    value: _progressValue,
                                    backgroundColor: AppColors.backgroundSoft,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _completed
                                      ? 'Тәжірибе толық орындалды. Қажет болса, жазбаңызды толықтыра аласыз.'
                                      : 'Келесі белгіленетін қадам: $nextStepNumber',
                                  style: const TextStyle(
                                    color: AppColors.mutedText,
                                  ),
                                ),
                                if (_lastSavedAt != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Соңғы сақтау: ${_formatTime(_lastSavedAt!)}',
                                    style: const TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Қадамдар',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ..._steps.asMap().entries.map((entry) {
                                  final stepNumber = entry.key + 1;
                                  final completed =
                                      _completed || stepNumber <= _currentStep;
                                  final active = !_completed &&
                                      stepNumber == _currentStep + 1;

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: completed
                                            ? AppColors.backgroundSoft
                                            : active
                                                ? AppColors.card
                                                : AppColors.primary
                                                    .withValues(alpha: 0.07),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: active
                                              ? AppColors.primary
                                              : Colors.transparent,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: completed
                                                  ? AppColors.primary
                                                  : AppColors.card,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Center(
                                              child: completed
                                                  ? const Icon(
                                                      Icons.check,
                                                      size: 16,
                                                      color: Colors.white,
                                                    )
                                                  : Text(
                                                      '$stepNumber',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              entry.value,
                                              style: TextStyle(
                                                color: completed
                                                    ? AppColors.primary
                                                    : AppColors.secondaryText,
                                                height: 1.45,
                                                fontWeight: active
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          SectionCard(
                            background: _completed
                                ? AppColors.warningBg
                                : AppColors.primary.withValues(alpha: 0.07),
                            borderColor: Colors.transparent,
                            showShadow: false,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _completed
                                      ? 'Тәжірибеден кейінгі белгі'
                                      : 'Қысқа жазба',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: _completed
                                        ? AppColors.warningText
                                        : AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _completed
                                      ? 'Қандай өзгеріс байқағаныңызды жазып қойыңыз. Бұл жазба базаға сақталады.'
                                      : 'Тәжірибе кезіндегі күйіңізді жазыңыз. Жазба автоматты түрде сақталады.',
                                  style: TextStyle(
                                    color: _completed
                                        ? AppColors.warningText
                                        : AppColors.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _notesController,
                                  minLines: 3,
                                  maxLines: 5,
                                  onChanged: (_) => _scheduleAutosave(),
                                  decoration: const InputDecoration(
                                    hintText: 'Тәжірибе барысында не өзгерді?',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _saving ? null : _saveDraft,
                              child: Text(
                                _saving ? 'Сақталуда...' : 'Жазбаны сақтау',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: _saving
                                  ? null
                                  : _completed
                                      ? () => Navigator.of(context).pop()
                                      : _advanceProgress,
                              child: Text(
                                _completed
                                    ? 'Жабу'
                                    : _currentStep + 1 >= _stepsCount
                                        ? 'Аяқталды деп белгілеу'
                                        : 'Келесі қадамды белгілеу',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _loadProgress() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      if (mounted) {
        setState(() => _loadingProgress = false);
      }
      return;
    }

    try {
      final progress = await _service.fetchProgress(token, widget.practice.id);
      if (!mounted) {
        return;
      }

      _hydrating = true;
      if (progress != null) {
        _notesController.text = progress.reflectionNote ?? '';
      }
      final restoredTimer = _restoreRemainingSeconds(progress);
      final shouldResumeTimer =
          (progress?.timerIsRunning ?? false) && restoredTimer > 0;
      setState(() {
        _currentStep =
            (progress?.lastCompletedStep ?? 0).clamp(0, _stepsCount).toInt();
        _completed = progress?.isCompleted ?? false;
        _lastSavedAt = progress?.updatedAt;
        _remainingSeconds = restoredTimer;
        _timerRunning = shouldResumeTimer;
        _loadingProgress = false;
        _hasUnsavedChanges = false;
      });
      if (shouldResumeTimer) {
        _resumeCountdown();
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _loadingProgress = false);
      AppToast.showError(context, e.toString());
    } finally {
      _hydrating = false;
    }
  }

  void _scheduleAutosave() {
    if (_hydrating || _loadingProgress) {
      return;
    }
    _hasUnsavedChanges = true;
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 700), () async {
      await _persistProgress(
        status: _completed
            ? 'completed'
            : _currentStep > 0
                ? 'in_progress'
                : 'not_started',
        stepCount: _currentStep,
      );
    });
  }

  Future<void> _startTimer() async {
    if (_remainingSeconds <= 0) {
      setState(() => _remainingSeconds = _totalSeconds);
    }
    setState(() => _timerRunning = true);
    _resumeCountdown();
    await _persistProgress(
      status: _completed
          ? 'completed'
          : _currentStep > 0
              ? 'in_progress'
              : 'not_started',
      stepCount: _currentStep,
    );
  }

  Future<void> _pauseTimer() async {
    _countdownTimer?.cancel();
    setState(() => _timerRunning = false);
    await _persistProgress(
      status: _completed
          ? 'completed'
          : _currentStep > 0
              ? 'in_progress'
              : 'not_started',
      stepCount: _currentStep,
    );
  }

  Future<void> _resetTimer() async {
    _countdownTimer?.cancel();
    setState(() {
      _timerRunning = false;
      _remainingSeconds = _totalSeconds;
    });
    await _persistProgress(
      status: _completed
          ? 'completed'
          : _currentStep > 0
              ? 'in_progress'
              : 'not_started',
      stepCount: _currentStep,
    );
  }

  void _resumeCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _timerRunning = false;
        });
        _persistProgress(
          status: _completed
              ? 'completed'
              : _currentStep > 0
                  ? 'in_progress'
                  : 'not_started',
          stepCount: _currentStep,
        );
        AppToast.showSuccess(context, 'Таймер аяқталды');
        return;
      }
      setState(() => _remainingSeconds -= 1);
    });
  }

  int _restoreRemainingSeconds(TherapyProgressModel? progress) {
    final savedSeconds = progress?.timerRemainingSeconds;
    if (savedSeconds == null) {
      return _totalSeconds;
    }

    var restored = savedSeconds.clamp(0, _totalSeconds);
    if ((progress?.timerIsRunning ?? false) && progress?.timerStartedAt != null) {
      final elapsed =
          DateTime.now().difference(progress!.timerStartedAt!.toLocal()).inSeconds;
      restored = (restored - elapsed).clamp(0, _totalSeconds);
    }
    return restored;
  }

  Future<void> _saveDraft() async {
    final saved = await _persistProgress(
      status: _completed
          ? 'completed'
          : _currentStep > 0
              ? 'in_progress'
              : 'not_started',
      stepCount: _currentStep,
    );
    if (saved != null && mounted) {
      AppToast.showSuccess(context, 'Тәжірибе жазбасы сақталды');
    }
  }

  Future<void> _advanceProgress() async {
    final nextStep = (_currentStep + 1).clamp(0, _stepsCount);
    final completed = nextStep >= _stepsCount;
    final saved = await _persistProgress(
      status: completed ? 'completed' : 'in_progress',
      stepCount: nextStep,
    );
    if (saved == null || !mounted) {
      return;
    }

    setState(() {
      _currentStep = saved.lastCompletedStep.clamp(0, _stepsCount).toInt();
      _completed = saved.isCompleted;
    });

    AppToast.showSuccess(
      context,
      completed ? 'Тәжірибе толық сақталды' : 'Келесі қадам сақталды',
    );
  }

  Future<void> _flushAutosave() async {
    _autosaveTimer?.cancel();
    if (!_hasUnsavedChanges && !_timerRunning) {
      return;
    }
    await _persistProgress(
      status: _completed
          ? 'completed'
          : _currentStep > 0
              ? 'in_progress'
              : 'not_started',
      stepCount: _currentStep,
    );
  }

  Future<TherapyProgressModel?> _persistProgress({
    required String status,
    required int stepCount,
    bool showToast = false,
    String? successMessage,
  }) async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      return null;
    }

    setState(() => _saving = true);
    try {
      final saved = await _service.saveProgress(
        token,
        therapyId: widget.practice.id,
        lastCompletedStep: stepCount,
        status: status,
        reflectionNote: _normalizedNote,
        timerRemainingSeconds: _remainingSeconds,
        timerStartedAt: _timerRunning ? DateTime.now() : null,
        timerIsRunning: _timerRunning,
      );
      if (!mounted) {
        return saved;
      }
      setState(() {
        _lastSavedAt = saved.updatedAt;
        _hasUnsavedChanges = false;
      });
      if (showToast && successMessage != null) {
        AppToast.showSuccess(context, successMessage);
      }
      return saved;
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, e.toString());
      }
      return null;
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String? get _normalizedNote {
    final trimmed = _notesController.text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _formatTime(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimerStatusBadge extends StatelessWidget {
  const _TimerStatusBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
