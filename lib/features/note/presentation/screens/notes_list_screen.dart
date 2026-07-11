// lib/features/note/presentation/screens/notes_list_screen.dart
//
// Entry point of the Notes flow for a given Space. Push this screen from
// wherever your Space Detail screen exposes a "Notes" tab/button, e.g.:
//
//   Navigator.push(context, MaterialPageRoute(builder: (_) => NotesListScreen(
//     workspaceId: workspaceId,
//     spaceId: space.id,
//     spaceName: space.name,
//   )));
//
// Search: there is no search endpoint in FilterRequest/NoteRemoteDataSource
// today, so the search icon filters the already-loaded page client-side
// (title + previewText). If/when a real search param is added server-side,
// swap `_visibleNotes` for a call to `getNotes(filter: FilterRequest(search: ...))`.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/dependency_injection.dart';
import '../../data/models/note_model.dart';
import '../../logic/note_cubit/note_cubit.dart';
import '../../logic/note_cubit/note_state.dart';
import '../note_ui_types.dart';
import '../widgets/create_note_bottom_sheet.dart';
import '../widgets/note_card.dart';
import 'note_details_screen.dart';
import '../../../../core/constants/app_strings.dart';

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({
    super.key,
    required this.workspaceId,
    required this.spaceId,
    required this.spaceName,
    this.accentColor = const Color(0xFF6C5CE7),
  });

  final int workspaceId;
  final String spaceId;
  final String spaceName;

  /// The space's real accent color — defaults to this package's original
  /// hardcoded chrome purple so the screen still works standalone.
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NoteCubit>()..getNotes(workspaceId, spaceId),
      child: _NotesListView(
        workspaceId: workspaceId,
        spaceId: spaceId,
        spaceName: spaceName,
        accentColor: accentColor,
      ),
    );
  }
}

class _NotesListView extends StatefulWidget {
  const _NotesListView({
    required this.workspaceId,
    required this.spaceId,
    required this.spaceName,
    required this.accentColor,
  });

  final int workspaceId;
  final String spaceId;
  final String spaceName;
  final Color accentColor;

  @override
  State<_NotesListView> createState() => _NotesListViewState();
}

class _NotesListViewState extends State<_NotesListView> {
  bool _searching = false;
  String _query = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<NoteModel> _visibleNotes(List<NoteModel> all) {
    if (_query.trim().isEmpty) return all;
    final q = _query.trim().toLowerCase();
    return all
        .where((n) => n.title.toLowerCase().contains(q) || n.previewText.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FC),
      appBar: _buildAppBar(context),
      body: BlocBuilder<NoteCubit, NoteState>(
        builder: (context, state) {
          if (state is NoteLoading || state is NoteInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is NoteError) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context.read<NoteCubit>().getNotes(widget.workspaceId, widget.spaceId),
            );
          }

          // NotesSuccess is the only state carrying the notes list. Other
          // states (e.g. NoteDetailSuccess bubbling up from a shared cubit)
          // simply keep whatever was last rendered instead of crashing.
          final data = state is NotesSuccess ? state.data.items : const <NoteModel>[];
          final notes = _visibleNotes(data);

          if (data.isEmpty) {
            return _EmptyView(
              accentColor: widget.accentColor,
              onCreate: () => showCreateNoteSheet(
                context,
                workspaceId: widget.workspaceId,
                spaceId: widget.spaceId,
                accentColor: widget.accentColor,
              ),
            );
          }
          if (notes.isEmpty) {
            return Center(
              child: Text(AppStrings.ntNoNotesMatchSearch, style: TextStyle(color: Color(0xFF9A9AAE))),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<NoteCubit>().getNotes(widget.workspaceId, widget.spaceId),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return NoteCard(
                  note: note,
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<NoteCubit>(),
                            child: NoteDetailsScreen(
                              workspaceId: widget.workspaceId,
                              spaceId: widget.spaceId,
                              initialNote: note,
                              accentColor: widget.accentColor,
                            ),
                          ),
                        ),
                      )
                      // The Details screen leaves the shared NoteCubit's last
                      // emitted state as NoteDetailSuccess (from getNoteById),
                      // not NotesSuccess — re-fetch on return so this list
                      // renders the notes again instead of the empty state.
                      .then((_) => context.read<NoteCubit>().getNotes(widget.workspaceId, widget.spaceId)),
                  onLongPress: () => _showQuickActions(context, note),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: widget.accentColor,
        onPressed: () => showCreateNoteSheet(
          context,
          workspaceId: widget.workspaceId,
          spaceId: widget.spaceId,
          accentColor: widget.accentColor,
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFF7F7FC),
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: widget.accentColor.withOpacity(0.12), shape: BoxShape.circle),
          child: Icon(Icons.arrow_back, size: 18, color: widget.accentColor),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: _searching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: AppStrings.ntSearchNotes,
                border: InputBorder.none,
              ),
              onChanged: (v) => setState(() => _query = v),
            )
          : Text(widget.spaceName, style: const TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w700)),
      actions: [
        IconButton(
          icon: Icon(_searching ? Icons.close : Icons.search, color: const Color(0xFF1A1A2E)),
          onPressed: () => setState(() {
            _searching = !_searching;
            if (!_searching) {
              _query = '';
              _searchController.clear();
            }
          }),
        ),
      ],
    );
  }

  void _showQuickActions(BuildContext context, NoteModel note) {
    final cubit = context.read<NoteCubit>();
    // Pinning a Voice/Image note requires re-sending its file on every
    // update (backend re-validates + rebuilds Assets each time — see
    // note_remote_data_source.dart header), so that option is hidden here
    // rather than offering an action that will fail.
    final canTogglePin = note.type == 'Text' || note.type == 'HandDraw';
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canTogglePin)
              ListTile(
                leading: Icon(note.isPinned ? Icons.push_pin_outlined : Icons.push_pin),
                title: Text(note.isPinned ? AppStrings.ntUnpinNote : AppStrings.ntPinNote),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  cubit.togglePin(workspaceId: widget.workspaceId, spaceId: widget.spaceId, note: note);
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
            title: Text(AppStrings.ntDelete, style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.of(sheetContext).pop();
                cubit.deleteNote(widget.workspaceId, widget.spaceId, note.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.onCreate, required this.accentColor});
  final VoidCallback onCreate;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sticky_note_2_outlined, size: 56, color: Color(0xFFC8C8DC)),
            const SizedBox(height: 16),
            Text(AppStrings.ntNoNotesYet, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 6),
            const Text(
              'Capture ideas as text, voice, images or sketches.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9A9AAE)),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onCreate,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.add),
              label: Text(AppStrings.ntNewNote),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF6B6B80))),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(AppStrings.ntRetry)),
          ],
        ),
      ),
    );
  }
}
