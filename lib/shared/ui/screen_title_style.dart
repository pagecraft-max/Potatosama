import 'package:flutter/material.dart';

/// One title style shared by the main tab screens.
TextStyle? screenTitleStyle(BuildContext context) => Theme.of(context)
    .textTheme
    .headlineSmall
    ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4);
