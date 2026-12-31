// Copyright 2026 rbuache
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// SPDX-License-Identifier: Apache-2.0

/// Slate — a compact widget kit for desktop tools.
///
/// The look is the one editors and IDEs converged on: flat surfaces, hairline
/// rules instead of elevation, dense rows, one restrained accent, and controls
/// that show their affordance when you reach for them rather than shouting it
/// at rest.
///
/// The kit is deliberately free of anything application-specific — no
/// controllers, no models, no localisations. Widgets take the strings they
/// display as parameters, so the caller owns translation.
///
/// Wrap the app once and every widget below finds the theme:
///
/// ```dart
/// const slate = SlateThemeData.dark();
/// MaterialApp(
///   theme: slate.toMaterialTheme(),
///   builder: (context, child) => SlateTheme(data: slate, child: child!),
/// );
/// ```
library;

export 'src/slate_activity_bar.dart';
export 'src/slate_color.dart';
export 'src/slate_context_menu.dart';
export 'src/slate_controls.dart';
export 'src/slate_data_grid.dart';
export 'src/slate_dialog.dart';
export 'src/slate_focus.dart';
export 'src/slate_icons.dart';
export 'src/slate_menu.dart';
export 'src/slate_menu_keys.dart';
export 'src/slate_metrics.dart';
export 'src/slate_palette.dart';
export 'src/slate_panel.dart';
export 'src/slate_popover.dart';
export 'src/slate_radio.dart';
export 'src/slate_ribbon.dart';
export 'src/slate_ribbon_button.dart';
export 'src/slate_ribbon_split_button.dart';
export 'src/slate_scrollbar.dart';
export 'src/slate_select.dart';
export 'src/slate_split_button.dart';
export 'src/slate_split_view.dart';
export 'src/slate_status_bar.dart';
export 'src/slate_tabs.dart';
export 'src/slate_theme.dart';
export 'src/slate_tree_row.dart';
