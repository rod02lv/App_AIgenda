// lib/features/space/presentation/screens/space_detail_screen.dart
//
// REDESIGN — Space Overview page (زي الصورة)
// اتشال الـ TabBar (Tasks/Notes/Analytics) خالص.
// اتشالت جزئية الـ Team (مفيهاش endpoint حاليًا).
// دلوقتي صفحة واحدة سكرول: Header+Stats → Tasks preview → Notes preview
// كل section فيه "View all" بيودّي لشاشة كاملة.

// FIXED (integration pass):
//   • note_color_service.dart import removed — the real Notes package (v2)
//     has no per-note color picker, so nothing here ever called it. If you
//     add a color-picker to the note create screens later, wire it back in
//     the same way SpaceColorService is used below.
//   • features/note/... -> features/note/... (case mismatch — see
//     dependency_injection.dart for the full explanation).
//   • CreateNoteSheet / NotesTab / TasksListView / CreateTaskSheet don't
//     exist in either real package — they were the old, unbuilt integration
//     surface. Swapped for the actual entry points:
//       Notes  -> NotesListScreen (full screen, self-contained)
//       Tasks  -> TasksListScreen (full screen, self-contained)
//                 + CreateTaskScreen for the FAB's "New Task" action
//                 (was expecting a CreateTaskSheet bottom sheet; the real
//                 Task package builds a full page instead)
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../config/dependency_injection.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/utils/permission_checker.dart';

import '../../../note/logic/note_cubit/note_cubit.dart';
import '../../../note/logic/note_cubit/note_state.dart';
import '../../../note/presentation/widgets/create_note_bottom_sheet.dart';
import '../../../note/presentation/screens/notes_list_screen.dart';
import '../../../note/data/models/note_model.dart';

import '../../data/models/space_model.dart';
import '../utils/space_color_service.dart';
import '../widgets/space_details/space_detail_header.dart';
import '../widgets/space_details/overview/section_header_link.dart';
import '../widgets/space_details/overview/task_preview_card.dart';
import '../widgets/space_details/overview/note_preview_card.dart';

import '../../../task/logic/task_cubit/task_cubit.dart';
import '../../../task/logic/task_cubit/task_state.dart';
import '../../../task/logic/subtask_cubit/subtask_cubit.dart';
import '../../../task/presentation/screens/tasks_list_screen.dart';
import '../../../task/presentation/screens/create_task_screen.dart';
import '../../../task/enums/task_status.dart';
import '../../../task/data/models/task_model.dart';

// ─────────────────────────────────────────────────────────────

class SpaceDetailScreen extends StatelessWidget {
  final int workspaceId;
  final SpaceModel space;
  final bool isCurrentUserOwner;
  final List<String> userPermissions;

  /// ✅ Real data — لازم تتبعت من مكان فتح الشاشة (مثلاً workspace.numberOfMembers)
  /// (لسه مستخدمة بس في كارت TEAM في الـ stats row فوق)
  final int teamCount;

  const SpaceDetailScreen({
    super.key,
    required this.workspaceId,
    required this.space,
    required this.isCurrentUserOwner,
    required this.userPermissions,
    this.teamCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<TaskCubit>()..getTasks(workspaceId, space.id),
        ),
        // NOTE: nothing in this file reads this SubTaskCubit anymore after
        // the integration fixes (CreateTaskScreen owns its own instance).
        // Left in place in case `task_preview_card.dart` or another widget
        // not included in what you shared reads it from context — remove
        // if you confirm it's unused.
        BlocProvider(
          create: (ctx) => getIt<SubTaskCubit>(param1: ctx.read<TaskCubit>()),
        ),
        BlocProvider(
          create: (_) => getIt<NoteCubit>()..getNotes(workspaceId, space.id),
        ),
      ],
      child: _SpaceDetailBody(
        workspaceId: workspaceId,
        space: space,
        teamCount: teamCount,
        checker: PermissionChecker(
          isOwner: isCurrentUserOwner,
          permissions: userPermissions,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────

class _SpaceDetailBody extends StatefulWidget {
  final int workspaceId;
  final SpaceModel space;
  final int teamCount;
  final PermissionChecker checker;

  const _SpaceDetailBody({
    required this.workspaceId,
    required this.space,
    required this.teamCount,
    required this.checker,
  });

  @override
  State<_SpaceDetailBody> createState() => _SpaceDetailBodyState();
}

class _SpaceDetailBodyState extends State<_SpaceDetailBody> {
  late Color _color;

  @override
  void initState() {
    super.initState();
    _color = AppColors.primary;
    _loadColor();
  }


  Future<void> _loadColor() async {
    final c = await SpaceColorService.load(widget.space.id);
    if (mounted) setState(() => _color = c);
  }

  // ── Task actions ───────────────────────────────────────────

  // FIXED: `CreateTaskSheet` (a bottom sheet with an `onCreated` callback)
  // doesn't exist in the real Task package — it builds a full-page
  // `CreateTaskScreen` instead, which owns its own TaskCubit/SubTaskCubit
  // internally and does the create + subtasks + assignees itself. So this
  // pushes that screen instead of showing a sheet, then refreshes THIS
  // screen's shared TaskCubit on return (CreateTaskScreen has no idea this
  // space-overview TaskCubit exists — it's a separate instance).
  Future<void> _openAddTask(BuildContext context) async {
    if (!widget.checker.canCreateTask) return;
    final taskCubit = context.read<TaskCubit>();
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(
          workspaceId: widget.workspaceId,
          spaceId: widget.space.id,
          accentColor: _color,
        ),
      ),
    );
    if (created == true) {
      taskCubit.getTasks(widget.workspaceId, widget.space.id);
    }
  }

  // ── note actions ───────────────────────────────────────────

  // FIXED: `CreateNoteSheet` (unified sheet, `onCreated(title, plainText,
  // noteType, colorIndex)` callback + local color picking) doesn't exist in
  // the real Notes package (v2). The real entry point is
  // `showCreateNoteSheet()`, which shows its own Text/Voice/Image/Canvas
  // picker and pushes the matching full-screen create flow — it reads
  // `NoteCubit` from context itself and already refreshes the notes list
  // internally, so no manual `getNotes()`/color-saving call is needed here.
  // NoteColorService is gone (see CHANGELOG) — v2 has no per-note color
  // picker, only `accentColor` (the space's color) threaded through below.
  void _openAddNote(BuildContext context) {
    if (!widget.checker.canCreateNote) return;
    showCreateNoteSheet(
      context,
      workspaceId: widget.workspaceId,
      spaceId: widget.space.id,
      accentColor: _color,
    );
  }

  // ── Unified FAB creation sheet ─────────────────────────────
  void _openCreationSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => _CreationSheet(
        accentColor: _color,
        canCreateTask: widget.checker.canCreateTask,
        canCreateNote: widget.checker.canCreateNote,
        onTask: () {
          Navigator.pop(sheetCtx);
          _openAddTask(context);
        },
        onNote: () {
          Navigator.pop(sheetCtx);
          _openAddNote(context);
        },
      ),
    );
  }

  // ── Space edit/delete ─────────────────────────────────────
  void _onEditSpace() {
    // TODO: open edit space sheet (EditSpaceSheet)
  }

  void _onDeleteSpace(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(AppStrings.spDeleteSpaceTitle,
            style:
                GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
        content: Text(
          AppStrings.spDeleteSpaceMessage,
          style:
              GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.spCancel,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: call SpaceCubit.deleteSpace
            },
            child: Text(AppStrings.spDelete,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  // ── Preview helpers ─────────────────────────────────────────

  List<TaskModel> _previewTasks(List<TaskModel> tasks) {
    final notDone = tasks.where((t) => t.status != TaskStatus.done).toList();
    final done = tasks.where((t) => t.status == TaskStatus.done).toList();
    return [...notDone, ...done].take(3).toList();
  }

  List<NoteModel> _previewNotes(List<NoteModel> notes) {
    final pinned = notes.where((n) => n.isPinned).toList();
    final rest = notes.where((n) => !n.isPinned).toList();
    return [...pinned, ...rest].take(2).toList();
  }

  // ── View all navigation ─────────────────────────────────────
  // FIXED: both `_AllTasksScreen`/`TasksListView` and `_AllNotesScreen`/
  // `NotesTab` were wrappers around widgets that don't exist in the real
  // packages. `TasksListScreen` and `NotesListScreen` are already complete,
  // self-contained pages (their own header, list, FAB, create/details
  // navigation) — no wrapper needed, just push them directly. Each owns its
  // own TaskCubit/NoteCubit instance, so this space-overview's shared
  // cubits are refreshed on return to keep the preview section in sync.

  Future<void> _openAllTasks(BuildContext context) async {
    final taskCubit = context.read<TaskCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TasksListScreen(
          workspaceId: widget.workspaceId,
          spaceId: widget.space.id,
          accentColor: _color,
        ),
      ),
    );
    if (context.mounted) {
      taskCubit.getTasks(widget.workspaceId, widget.space.id);
    }
  }

  Future<void> _openAllNotes(BuildContext context) async {
    final noteCubit = context.read<NoteCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotesListScreen(
          workspaceId: widget.workspaceId,
          spaceId: widget.space.id,
          spaceName: widget.space.name,
          accentColor: _color,
        ),
      ),
    );
    if (context.mounted) {
      noteCubit.getNotes(widget.workspaceId, widget.space.id);
    }
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<TaskCubit, TaskState>(
          builder: (context, taskState) {
            final tasks =
                taskState is TasksSuccess ? taskState.data.items : <TaskModel>[];

            return BlocBuilder<NoteCubit, NoteState>(
              builder: (context, noteState) {
                final notes =
                    noteState is NotesSuccess ? noteState.data.items : <NoteModel>[];

                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, tasks, notes),
                      const SizedBox(height: AppValues.paddingXl),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppValues.horizontalPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTasksSection(context, taskState, tasks),
                            const SizedBox(height: AppValues.paddingXl),
                            _buildNotesSection(context, noteState, notes),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_create',
        onPressed: () => _openCreationSheet(context),
        backgroundColor: _color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _buildHeader(
      BuildContext context, List<TaskModel> tasks, List<NoteModel> notes) {
    final doneCount = tasks.where((t) => t.status == TaskStatus.done).length;
    final totalTasks = tasks.length;
    final completionPct =
        totalTasks == 0 ? 0 : ((doneCount / totalTasks) * 100).round();
    final pinnedCount = notes.where((n) => n.isPinned).length;

    return SpaceDetailHeader(
      spaceName: widget.space.name,
      spaceDescription: widget.space.description ?? '',
      spaceIcon: widget.space.iconCode,
      color: _color,
      completionPct: completionPct,
      taskCount: totalTasks,
      doneCount: doneCount,
      noteCount: notes.length,
      pinnedNoteCount: pinnedCount,
      teamCount: widget.teamCount,
      onEdit: _onEditSpace,
      onDelete: () => _onDeleteSpace(context),
    );
  }

  // ── Tasks section ─────────────────────────────────────────
  Widget _buildTasksSection(
      BuildContext context, TaskState state, List<TaskModel> tasks) {
    final preview = _previewTasks(tasks);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeaderLink(
          title: AppStrings.spTasksSection,
          onViewAll: () => _openAllTasks(context),
        ),
        const SizedBox(height: AppValues.paddingMd),
        if (state is TaskLoading)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(color: _color, strokeWidth: 2),
            ),
          )
        else if (preview.isEmpty)
          _EmptyHint(
            text: AppStrings.spNoTasksYet,
            color: _color,
          )
        else
          ...preview.asMap().entries.map(
                (e) => TaskPreviewCard(
                  task: e.value,
                  index: e.key,
                  accentColor: _color,
                  onToggle: () {
                    final next = e.value.status == TaskStatus.done
                        ? TaskStatus.todo
                        : TaskStatus.done;
                    context.read<TaskCubit>().updateTaskStatus(
                          workspaceId: widget.workspaceId,
                          spaceId: widget.space.id,
                          taskId: e.value.id,
                          status: next.index,
                        );
                  },
                ),
              ),
      ],
    );
  }

  // ── Notes section ─────────────────────────────────────────
  Widget _buildNotesSection(
      BuildContext context, NoteState state, List<NoteModel> notes) {
    final preview = _previewNotes(notes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeaderLink(
          title: AppStrings.spNotesSection,
          onViewAll: () => _openAllNotes(context),
        ),
        const SizedBox(height: AppValues.paddingMd),
        if (state is NoteLoading)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(color: _color, strokeWidth: 2),
            ),
          )
        else if (preview.isEmpty)
          _EmptyHint(
            text: AppStrings.spNoNotesYet,
            color: _color,
          )
        else
          ...preview.map(
            (n) => NotePreviewCard(
              note: n,
              accentColor: _color,
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Empty state hint — نص بسيط لما القسم يكون فاضي
// ─────────────────────────────────────────────────────────────
class _EmptyHint extends StatelessWidget {
  final String text;
  final Color color;

  const _EmptyHint({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppValues.radiusLg + 4),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.poppins(fontSize: 12.5, color: AppColors.textMuted),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// "View all" screens: FIXED — used to be _AllTasksScreen (wrapping
// a non-existent TasksListView) and _AllNotesScreen (wrapping a
// non-existent NotesTab). Both are now just direct pushes to the real
// TasksListScreen/NotesListScreen in _openAllTasks/_openAllNotes above
// — see those methods. _SimpleHeader is no longer needed either since
// TasksListScreen/NotesListScreen both already have their own header.
// ─────────────────────────────────────────────────────────────


// ─────────────────────────────────────────────────────────────
// Unified Creation Sheet — FAB → Task / note options
// ✅ عدّلنا الشيت بحيث تبقى كارت واحدة للـ Task وكارت واحدة للـ note
//    (اختيار نوع النوت Text/Voice/Draw بقى جوه شاشة إنشاء النوت نفسها)
// ─────────────────────────────────────────────────────────────
class _CreationSheet extends StatelessWidget {
  final Color accentColor;
  final bool canCreateTask;
  final bool canCreateNote;
  final VoidCallback onTask;
  // Was `void Function(String type)` — the old unified sheet picked the
  // note type itself. The real Notes package's own bottom sheet
  // (`showCreateNoteSheet`) now owns that choice, so this just opens it.
  final VoidCallback onNote;

  const _CreationSheet({
    required this.accentColor,
    required this.canCreateTask,
    required this.canCreateNote,
    required this.onTask,
    required this.onNote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Create in this space',
            style: GoogleFonts.poppins(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _SheetOption(
                icon: Icons.task_alt_rounded,
                label: 'New Task',
                desc: 'Add to this space',
                tint: accentColor,
                enabled: canCreateTask,
                onTap: onTask,
              ),
              _SheetOption(
                icon: Icons.notes_rounded,
                label: 'New note',
                desc: 'Text, voice or draw',
                tint: const Color.fromARGB(255, 24, 109, 165),
                enabled: canCreateNote,
                onTap: onNote,
              ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Cancel',
                    style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String desc;
  final Color tint;
  final bool enabled;
  final VoidCallback onTap;

  const _SheetOption({
    required this.icon,
    required this.label,
    required this.desc,
    required this.tint,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [tint.withValues(alpha: 0.16), AppColors.white],
            ),
            borderRadius: BorderRadius.circular(AppValues.radiusLg + 4),
            border: Border.all(color: tint.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: AppColors.white, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.black.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}