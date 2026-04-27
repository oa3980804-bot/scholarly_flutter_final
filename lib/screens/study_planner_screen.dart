import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/planner_api.dart';

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  List<StudyPlan> _plans = [];
  bool _isLoading = true;
  String? _error;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final plans = await plannerApi.getPlans();
      if (mounted) setState(() { _plans = plans; _isLoading = false; });
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Connection error.'; _isLoading = false; });
    }
  }

  List<StudyPlan> get _selectedPlans => _plans.where((p) {
    final d = p.scheduledDate;
    return d.year == _selectedDate.year && d.month == _selectedDate.month && d.day == _selectedDate.day;
  }).toList();

  Color _priorityColor(String p) {
    switch (p) {
      case 'high': return const Color(0xFFA73B21);
      case 'low': return AppColors.tertiary;
      default: return AppColors.primary;
    }
  }

  void _showAddDialog() {
    final subjectCtrl = TextEditingController();
    final taskCtrl = TextEditingController();
    int duration = 60;
    String priority = 'normal';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: StatefulBuilder(builder: (_, setModal) => Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.outlineVariant, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('Add Study Plan', style: TextStyle(
            fontFamily: 'Manrope', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.onSurface,
          )),
          const SizedBox(height: 20),
          _ModalField(ctrl: subjectCtrl, hint: 'Subject (e.g. Physics)', label: 'Subject'),
          const SizedBox(height: 12),
          _ModalField(ctrl: taskCtrl, hint: 'Task description', label: 'Task'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DURATION', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 10,
                  fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 1.2)),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: duration,
                decoration: InputDecoration(
                  filled: true, fillColor: AppColors.surfaceContainer,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                items: [30, 45, 60, 90, 120].map((m) =>
                  DropdownMenuItem(value: m, child: Text('$m min',
                      style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14)))).toList(),
                onChanged: (v) => setModal(() => duration = v!),
              ),
            ])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('PRIORITY', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 10,
                  fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 1.2)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: priority,
                decoration: InputDecoration(
                  filled: true, fillColor: AppColors.surfaceContainer,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                items: ['low', 'normal', 'high'].map((p) =>
                  DropdownMenuItem(value: p, child: Text(p.toUpperCase(),
                      style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13)))).toList(),
                onChanged: (v) => setModal(() => priority = v!),
              ),
            ])),
          ]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (subjectCtrl.text.isEmpty || taskCtrl.text.isEmpty) return;
                Navigator.pop(ctx);
                try {
                  final plan = await plannerApi.createPlan(
                    subject: subjectCtrl.text.trim(),
                    task: taskCtrl.text.trim(),
                    scheduledDate: _selectedDate,
                    durationMinutes: duration,
                    priority: priority,
                  );
                  setState(() => _plans.add(plan));
                } catch (_) {}
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text('Add Plan', style: TextStyle(
                fontFamily: 'PlusJakartaSans', fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onPrimary,
              )),
            )),
        ])),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Study Planner', style: TextStyle(
            fontFamily: 'Manrope', fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.onSurface,
          )),
          Text(DateFormat('MMMM yyyy').format(_selectedDate), style: TextStyle(
            fontFamily: 'PlusJakartaSans', fontSize: 13, color: AppColors.onSurfaceVariant,
          )),
        ]),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: AppColors.primary, size: 28),
            onPressed: _showAddDialog,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(children: [
        // Day selector
        Container(
          height: 84,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            itemBuilder: (_, i) {
              final date = now.subtract(Duration(days: now.weekday - 1 - i));
              final isSelected = date.day == _selectedDate.day &&
                  date.month == _selectedDate.month && date.year == _selectedDate.year;
              final isToday = date.day == now.day && date.month == now.month;
              return GestureDetector(
                onTap: () => setState(() => _selectedDate = date),
                child: Container(
                  width: 44, margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(['Mo','Tu','We','Th','Fr','Sa','Su'][i], style: TextStyle(
                      fontFamily: 'PlusJakartaSans', fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
                    )),
                    const SizedBox(height: 4),
                    Text('${date.day}', style: TextStyle(
                      fontFamily: 'Manrope', fontSize: 16, fontWeight: FontWeight.w800,
                      color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                    )),
                    if (isToday && !isSelected)
                      Container(width: 4, height: 4, margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                  ]),
                ),
              );
            },
          ),
        ),

        // Plans list
        Expanded(child: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.wifi_off_rounded, color: AppColors.error, size: 40),
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: AppColors.error, fontFamily: 'PlusJakartaSans')),
                  const SizedBox(height: 16),
                  TextButton(onPressed: _load, child: Text('Retry',
                      style: TextStyle(color: AppColors.primary, fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w700))),
                ]))
              : _selectedPlans.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.calendar_today_outlined, color: AppColors.outlineVariant, size: 48),
                      const SizedBox(height: 12),
                      Text('No plans for this day', style: TextStyle(
                        fontFamily: 'PlusJakartaSans', fontSize: 16, color: AppColors.onSurfaceVariant,
                      )),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        icon: Icon(Icons.add_rounded, color: AppColors.primary, size: 18),
                        label: Text('Add a plan', style: TextStyle(
                          fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w600, color: AppColors.primary,
                        )),
                        onPressed: _showAddDialog,
                      ),
                    ]))
                  : RefreshIndicator(
                      onRefresh: _load, color: AppColors.primary,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        itemCount: _selectedPlans.length,
                        itemBuilder: (_, i) {
                          final plan = _selectedPlans[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: plan.isCompleted
                                  ? AppColors.surfaceContainerLow.withOpacity(0.5)
                                  : AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: plan.isCompleted
                                  ? AppColors.outlineVariant.withOpacity(0.1)
                                  : AppColors.outlineVariant.withOpacity(0.2)),
                            ),
                            child: Row(children: [
                              GestureDetector(
                                onTap: () async {
                                  try {
                                    final updated = await plannerApi.toggleComplete(plan.id);
                                    setState(() {
                                      final idx = _plans.indexWhere((p) => p.id == plan.id);
                                      if (idx >= 0) _plans[idx] = updated;
                                    });
                                  } catch (_) {}
                                },
                                child: Container(
                                  width: 28, height: 28,
                                  decoration: BoxDecoration(
                                    color: plan.isCompleted ? AppColors.primary : Colors.transparent,
                                    border: Border.all(
                                      color: plan.isCompleted ? AppColors.primary : AppColors.outlineVariant,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: plan.isCompleted
                                      ? Icon(Icons.check_rounded, color: AppColors.onPrimary, size: 16)
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(plan.subject, style: TextStyle(
                                  fontFamily: 'PlusJakartaSans', fontSize: 14, fontWeight: FontWeight.w700,
                                  color: plan.isCompleted ? AppColors.onSurfaceVariant : AppColors.onSurface,
                                  decoration: plan.isCompleted ? TextDecoration.lineThrough : null,
                                )),
                                const SizedBox(height: 2),
                                Text(plan.task, style: TextStyle(
                                  fontFamily: 'PlusJakartaSans', fontSize: 12, color: AppColors.onSurfaceVariant,
                                ), maxLines: 1, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 6),
                                Row(children: [
                                  Icon(Icons.timer_outlined, size: 12, color: AppColors.onSurfaceVariant),
                                  const SizedBox(width: 4),
                                  Text('${plan.durationMinutes} min', style: TextStyle(
                                    fontFamily: 'PlusJakartaSans', fontSize: 11, color: AppColors.onSurfaceVariant,
                                  )),
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _priorityColor(plan.priority).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(plan.priority.toUpperCase(), style: TextStyle(
                                      fontFamily: 'PlusJakartaSans', fontSize: 9, fontWeight: FontWeight.w700,
                                      color: _priorityColor(plan.priority),
                                    )),
                                  ),
                                ]),
                              ])),
                              IconButton(
                                icon: Icon(Icons.delete_outline_rounded, color: AppColors.outlineVariant, size: 20),
                                onPressed: () async {
                                  try {
                                    await plannerApi.deletePlan(plan.id);
                                    setState(() => _plans.removeWhere((p) => p.id == plan.id));
                                  } catch (_) {}
                                },
                              ),
                            ]),
                          );
                        },
                      ),
                    ),
        ),
      ]),
    );
  }
}

class _ModalField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final String label;
  const _ModalField({required this.ctrl, required this.hint, required this.label});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label.toUpperCase(), style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 10,
        fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 1.2)),
    const SizedBox(height: 8),
    TextField(
      controller: ctrl,
      style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, color: AppColors.onSurface),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.onSurfaceVariant.withOpacity(0.5), fontFamily: 'PlusJakartaSans', fontSize: 15),
        filled: true, fillColor: AppColors.surfaceContainer,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    ),
  ]);
}
