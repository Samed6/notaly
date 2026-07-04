import 'package:flutter/material.dart';

/// Contrôleur de texte qui met en forme visuellement les portions de texte
/// entourées de `**...**` (gras) ou `*...*` (italique) pendant la saisie,
/// tout en gardant les marqueurs visibles (atténués) dans le texte brut stocké.
class MarkdownTextEditingController extends TextEditingController {
  MarkdownTextEditingController({super.text});

  static final RegExp _pattern = RegExp(r'\*\*[^*\n]+\*\*|\*[^*\n]+\*');

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final source = text;
    final children = <TextSpan>[];
    int cursor = 0;

    for (final match in _pattern.allMatches(source)) {
      if (match.start > cursor) {
        children.add(TextSpan(text: source.substring(cursor, match.start), style: style));
      }

      final token = match.group(0)!;
      final isBold = token.startsWith('**');
      final markerLength = isBold ? 2 : 1;
      final inner = token.substring(markerLength, token.length - markerLength);
      final markerStyle = style?.copyWith(
        color: style.color?.withValues(alpha: 0.35),
      );
      final innerStyle = style?.copyWith(
        fontWeight: isBold ? FontWeight.bold : style.fontWeight,
        fontStyle: isBold ? style.fontStyle : FontStyle.italic,
      );

      children.add(TextSpan(text: token.substring(0, markerLength), style: markerStyle));
      children.add(TextSpan(text: inner, style: innerStyle));
      children.add(TextSpan(
        text: token.substring(token.length - markerLength),
        style: markerStyle,
      ));

      cursor = match.end;
    }

    if (cursor < source.length) {
      children.add(TextSpan(text: source.substring(cursor), style: style));
    }

    return TextSpan(style: style, children: children);
  }
}
