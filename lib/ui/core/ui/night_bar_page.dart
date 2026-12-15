import 'package:material_ui/material_ui.dart';

class NightBarPage extends StatelessWidget {
  const NightBarPage({required this.children, this.maxWidth = 940, super.key});

  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: EdgeInsets.fromLTRB(
            constraints.maxWidth <= 620 ? 16 : 24,
            constraints.maxWidth <= 620 ? 14 : 24,
            constraints.maxWidth <= 620 ? 16 : 24,
            24,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
