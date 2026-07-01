import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// full-screen wait, quiet while the launch picture covers it
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key, required this.message, this.quiet = false});

  final String message;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (quiet) {
      return Semantics(
        container: true,
        label: message,
        child: ColoredBox(
          color: colors.surface,
          child: const SizedBox.expand(),
        ),
      );
    }
    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: NumerSpace.lg),
              Text(
                message,
                style: context.text.body.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
