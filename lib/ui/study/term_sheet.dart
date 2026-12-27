import 'package:flutter/material.dart';

import '../../study/content/course.dart';
import '../../study/content/terms.dart';
import '../../study/model.dart';
import '../theme.dart';
import 'blocks.dart';
import 'lesson_player.dart';
import 'notebook.dart';
import 'rich.dart';

/// The peek: a line or two, the formula, and the way to the full definition.
Future<void> showTerm(BuildContext context, Term term) {
  final pens = Pens.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Highlight(child: Text(term.name, style: noteTitle(pens, 24))),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Rich(term.short, skip: term),
                    BlockView(term.example, skip: term),
                    if (term.tex != null) MathLine(term.tex!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(sheet);
                  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TermPage(term)));
                },
                child: const Text('להגדרה המלאה'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class TermPage extends StatelessWidget {
  const TermPage(this.term, {super.key});
  final Term term;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final lesson = lessonAt(term.lesson);
    return Scaffold(
      appBar: AppBar(),
      body: NotePage(
        children: [
          const SizedBox(height: square / 2),
          Padding(
            padding: noteSide,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: PenUnderline(child: Text(term.name, style: noteTitle(pens, 32))),
            ),
          ),
          Padding(
            padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
            child: Rich(term.short, skip: term),
          ),
          BlockView(term.example, skip: term),
          if (term.tex != null) Padding(padding: noteSide, child: MathLine(term.tex!)),
          for (final b in term.full) BlockView(b, skip: term),
          const SizedBox(height: square),
          MarginRow(
            onTap: lesson.ready
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => LessonPlayer(lesson)),
                  )
                : null,
            vertical: square / 2,
            mark: Text(
              '${lesson.n}',
              style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
            ),
            child: Text(
              lesson.ready
                  ? 'לשיעור שמלמד את זה: ${lesson.title}'
                  : 'השיעור "${lesson.title}" מלמד את זה. הוא עוד נכתב.',
              style: noteText(
                pens,
                weight: lesson.ready ? FontWeight.w500 : null,
                color: lesson.ready ? pens.ink : pens.muted,
              ),
            ),
          ),
          const SizedBox(height: square),
        ],
      ),
    );
  }
}

/// Every concept, searchable.
class GlossaryPage extends StatefulWidget {
  const GlossaryPage({super.key});

  @override
  State<GlossaryPage> createState() => _GlossaryPageState();
}

class _GlossaryPageState extends State<GlossaryPage> {
  String _find = '';

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final shown = [
      for (final t in terms)
        if (t.name.contains(_find) || t.forms.any((f) => f.contains(_find))) t,
    ]..sort((a, b) => a.name.compareTo(b.name));
    return NotePage(
      children: [
        SizedBox(height: MediaQuery.paddingOf(context).top + square / 2),
        Padding(
          padding: noteSide,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: PenUnderline(child: Text('מושגים', style: noteTitle(pens, 32))),
          ),
        ),
        Padding(
          padding: noteSide,
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'חיפוש מושג',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _find = v.trim()),
          ),
        ),
        const SizedBox(height: square / 2),
        if (shown.isEmpty)
          Padding(
            padding: noteSide,
            child: Text(
              'אין מושג כזה עדיין. אפשר לנסות מילה קצרה יותר.',
              style: noteText(pens, color: pens.muted),
            ),
          ),
        for (final (i, t) in shown.indexed)
          MarginRow(
            onTap: () =>
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TermPage(t))),
            // The first entry of each letter opens it, as in a dictionary.
            mark: i == 0 || shown[i - 1].name[0] != t.name[0]
                ? Text(
                    t.name[0],
                    style: noteText(pens, size: 20, color: pens.plum, weight: FontWeight.w700),
                  )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.name, style: noteText(pens, size: 18, weight: FontWeight.w700)),
                Rich(t.short, links: false, style: noteText(pens, size: 16, color: pens.muted)),
                const SizedBox(height: square),
              ],
            ),
          ),
      ],
    );
  }
}
