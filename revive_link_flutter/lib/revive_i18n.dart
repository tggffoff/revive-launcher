import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' as m;

import 'revive_i18n_fr.dart';

/// Languages supported by the Revive launcher.
enum ReviveLanguage { fr, en }

/// Current launcher language. The launcher updates it from its settings.
final ValueNotifier<ReviveLanguage> reviveLanguage =
    ValueNotifier<ReviveLanguage>(ReviveLanguage.fr);

ReviveLanguage reviveLanguageFromCode(String? code) {
  final raw = (code ?? '').toLowerCase().trim();
  if (raw.startsWith('en')) return ReviveLanguage.en;
  return ReviveLanguage.fr;
}

/// Makes every [Text] / [Tooltip] below it rebuild when the language changes
/// (even const ones, because they register as dependents of this scope).
class ReviveLanguageScope extends m.InheritedWidget {
  const ReviveLanguageScope({
    super.key,
    required this.language,
    required super.child,
  });

  final ReviveLanguage language;

  static ReviveLanguage of(m.BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<ReviveLanguageScope>();
    return scope?.language ?? reviveLanguage.value;
  }

  @override
  bool updateShouldNotify(ReviveLanguageScope oldWidget) {
    return oldWidget.language != language;
  }
}

class _FrenchTemplate {
  _FrenchTemplate(this.pattern, this.replacementParts);

  final RegExp pattern;
  final List<String> replacementParts;
}

final Map<String, String> _frenchCache = <String, String>{};
List<_FrenchTemplate>? _frenchTemplates;

List<_FrenchTemplate> _buildFrenchTemplates() {
  final templates = <_FrenchTemplate>[];
  for (final pair in kFrenchTemplates) {
    if (pair.length != 2) continue;
    final englishParts = pair[0].split('{}');
    final frenchParts = pair[1].split('{}');
    if (englishParts.length != frenchParts.length) continue;
    final buffer = StringBuffer('^');
    for (var i = 0; i < englishParts.length; i++) {
      if (i > 0) buffer.write('([\\s\\S]*?)');
      buffer.write(RegExp.escape(englishParts[i]));
    }
    buffer.write(r'$');
    try {
      templates.add(_FrenchTemplate(RegExp(buffer.toString()), frenchParts));
    } catch (_) {
      // Ignore a malformed template.
    }
  }
  return templates;
}

String? _translateTemplate(String text) {
  final templates = _frenchTemplates ??= _buildFrenchTemplates();
  for (final template in templates) {
    final match = template.pattern.firstMatch(text);
    if (match == null) continue;
    final buffer = StringBuffer(template.replacementParts[0]);
    for (var i = 1; i < template.replacementParts.length; i++) {
      final captured = match.group(i) ?? '';
      buffer.write(kFrenchStrings[captured] ?? captured);
      buffer.write(template.replacementParts[i]);
    }
    return buffer.toString();
  }
  return null;
}

/// Translates [text] for [language]. English text is returned unchanged.
String trFor(ReviveLanguage language, String text) {
  if (language == ReviveLanguage.en || text.isEmpty) return text;
  final cached = _frenchCache[text];
  if (cached != null) return cached;
  final translated = kFrenchStrings[text] ?? _translateTemplate(text) ?? text;
  if (_frenchCache.length > 6000) _frenchCache.clear();
  _frenchCache[text] = translated;
  return translated;
}

/// Translates [text] using the current launcher language.
String tr(String text) => trFor(reviveLanguage.value, text);

/// Nullable variant of [tr] (hint texts, error texts, tooltips...).
String? trN(String? text) => text == null ? null : tr(text);

/// Drop-in replacement for Flutter's [m.Text] that translates its string.
class Text extends m.StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  final String data;
  final m.TextStyle? style;
  final m.StrutStyle? strutStyle;
  final m.TextAlign? textAlign;
  final m.TextDirection? textDirection;
  final m.Locale? locale;
  final bool? softWrap;
  final m.TextOverflow? overflow;
  final m.TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final m.TextWidthBasis? textWidthBasis;
  final m.TextHeightBehavior? textHeightBehavior;
  final m.Color? selectionColor;

  @override
  m.Widget build(m.BuildContext context) {
    final language = ReviveLanguageScope.of(context);
    return m.Text(
      trFor(language, data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}

/// Drop-in replacement for Flutter's [m.Tooltip] that translates its message.
class Tooltip extends m.StatelessWidget {
  const Tooltip({super.key, this.message, this.child});

  final String? message;
  final m.Widget? child;

  @override
  m.Widget build(m.BuildContext context) {
    final language = ReviveLanguageScope.of(context);
    final text = message;
    if (text == null) return child ?? const m.SizedBox.shrink();
    return m.Tooltip(message: trFor(language, text), child: child);
  }
}
