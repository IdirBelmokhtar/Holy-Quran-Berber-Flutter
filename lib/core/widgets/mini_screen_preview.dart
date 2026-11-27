import 'package:flutter/material.dart';

enum PreviewLayout { page, ayahs }

/// A tiny drawn screen used to preview a theme or a reading mode.
class MiniScreenPreview extends StatelessWidget {
  const MiniScreenPreview({
    super.key,
    required this.bar,
    required this.background,
    required this.ink,
    required this.accent,
    this.layout = PreviewLayout.page,
    this.width = 52,
    this.height = 80,
  });

  final Color bar;
  final Color background;
  final Color ink;
  final Color accent;
  final PreviewLayout layout;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(9)),
        border: Border.all(color: ink.withValues(alpha: .15)),
      ),
      child: Column(
        children: [
          Container(height: height * .14, color: bar),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(width * .1),
              child: layout == PreviewLayout.page ? _page() : _ayahs(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(double factor, {Color? color, double thickness = 2.4}) {
    return FractionallySizedBox(
      widthFactor: factor,
      child: Container(
        height: thickness,
        decoration: BoxDecoration(
          color: color ?? ink.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(thickness),
        ),
      ),
    );
  }

  Widget _page() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _line(.7, color: accent, thickness: 5),
        for (final f in const [1.0, .9, 1.0, .85, 1.0, .6]) _line(f),
      ],
    );
  }

  Widget _ayahs() {
    Widget card() => Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .18),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [_line(1), const SizedBox(height: 3), _line(.6)],
      ),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [card(), card(), card()],
    );
  }
}
