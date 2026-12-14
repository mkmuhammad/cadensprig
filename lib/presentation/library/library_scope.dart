import 'package:flutter/widgets.dart';

import 'library_model.dart';

/// Shares the root library model with the shell and pushed routes.
class LibraryScope extends InheritedNotifier<LibraryModel> {
  const LibraryScope({
    super.key,
    required LibraryModel model,
    required super.child,
  }) : super(notifier: model);

  static LibraryModel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LibraryScope>()!.notifier!;
}
