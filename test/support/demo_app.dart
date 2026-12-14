import 'package:flutter/widgets.dart';
import 'package:podcast_ai/main.dart';

import 'demo_catalog.dart';

/// Builds the active app with a deterministic test catalog.
Widget demoApp() => MyApp(catalogOverride: createDemoCatalog());
