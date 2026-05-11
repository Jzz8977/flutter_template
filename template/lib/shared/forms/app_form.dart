import 'package:flutter/material.dart';

import 'app_form_controller.dart';

class AppFormScope extends InheritedWidget {
  const AppFormScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AppFormController controller;

  static AppFormController? maybeOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppFormScope>();
    return scope?.controller;
  }

  @override
  bool updateShouldNotify(AppFormScope old) => controller != old.controller;
}

class AppForm extends StatelessWidget {
  const AppForm({
    super.key,
    this.controller,
    required this.children,
    this.spacing = 16,
  });

  final AppFormController? controller;
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final spaced = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      spaced.add(children[i]);
      if (i != children.length - 1) {
        spaced.add(SizedBox(height: spacing));
      }
    }

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: spaced,
    );

    if (controller == null) return body;
    return AppFormScope(controller: controller!, child: body);
  }
}
