import 'package:flutter/material.dart';

enum LessonKind { lecture, lab, practice, other }

LessonKind lessonKindOf(String name) {
  final text = name.toLowerCase();
  if (text.contains('лек.')) return LessonKind.lecture;
  if (text.contains('лаб.')) return LessonKind.lab;
  if (text.contains('пр.')) return LessonKind.practice;
  return LessonKind.other;
}

String lessonKindLabel(LessonKind kind) {
  switch (kind) {
    case LessonKind.lecture:
      return 'Лекция';
    case LessonKind.lab:
      return 'Лабораторная';
    case LessonKind.practice:
      return 'Практика';
    case LessonKind.other:
      return 'Занятие';
  }
}

Color lessonKindColor(BuildContext context, LessonKind kind) {
  final scheme = Theme.of(context).colorScheme;
  switch (kind) {
    case LessonKind.lecture:
      return scheme.primaryContainer;
    case LessonKind.lab:
      return scheme.tertiaryContainer;
    case LessonKind.practice:
      return scheme.secondaryContainer;
    case LessonKind.other:
      return scheme.surfaceContainerHighest;
  }
}
