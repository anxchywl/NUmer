import 'package:flutter/widgets.dart';

// marks what stands where the content is still missing, a picture of the page waits for it
class NumerPending extends StatelessWidget {
  const NumerPending({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
