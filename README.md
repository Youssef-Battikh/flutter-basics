# Server Dashboard (Flutter, Android)

University project: an administration dashboard showing the state of virtual
servers, alerts, and graphs of simulated CPU/GPU usage. It is built step by
step. Done so far: step 1 (layout shell), step 2 (server list), step 3
(alerts list), step 4 (CPU / GPU line chart), step 5 (live simulation: a
timer updates servers, alerts and the chart every 2 seconds) and step 6
(responsive / pixel-perfect pass). The layout has three sizes: phone, tablet
and PC.

The Dart package is named `test_app`.

## Project constraints (apply to every step)

1. Android app in Flutter, kept as basic and bare-bones as possible.
2. "Pixel perfect" and responsive, especially for phones and tablets.
3. The base structure of the UI is built with `Row`, `Column`, `Expanded`
   and `Stack`.
4. Cards and indicators are custom graphical components (see `lib/widgets/`).

## Material import

Material now lives in the `material_ui` package, so every file imports
`package:material_ui/material_ui.dart` (not `package:flutter/material.dart`).

## First-time setup

This folder has the Dart code but not the generated `android/` folder. From
this folder run:

    flutter pub get
    flutter create --platforms=android --project-name test_app .
    flutter run

`flutter create` does not overwrite existing files, so `lib/` and
`pubspec.yaml` stay as they are. It will add a sample `test/widget_test.dart`
for the default counter app; this project has no tests, so delete the `test/`
folder after running it.

## Layout

| Width             | Layout                                                          |
|-------------------|-----------------------------------------------------------------|
| < 600 px (phone)  | Column: Servers, Alerts, CPU / GPU stacked, sharing the height  |
| 600-1023 (tablet) | Row: [Column: Servers, Alerts] beside [CPU / GPU]               |
| >= 1024 (PC)      | Column: [Row: Servers beside Alerts] above [CPU / GPU, full width] |

## Responsive and pixel-perfect rules

- The system font scale is capped at 1.3 (`maxTextScale` in `lib/theme.dart`)
  so the fixed-height rows never overflow.
- Lines, borders and the card accent bar are rounded to whole physical pixels
  with `snapToPixels` (`lib/theme.dart`), so they stay sharp on every density.
- The chart grid does the same inside its painter.
- The percent column of a server row grows with its text instead of wrapping.

## Files

- `lib/main.dart` - app entry point and theme
- `lib/theme.dart` - colors, spacing scale, breakpoint
- `lib/dashboard_page.dart` - page structure, responsive layouts, simulation timer
- `lib/simulation.dart` - fake live data: server CPU, GPU, chart samples, alerts
- `lib/widgets/dash_card.dart` - card component (Stack + Column + Row)
- `lib/widgets/status_indicator.dart` - status light drawn with `CustomPainter`
- `lib/widgets/usage_bar.dart` - usage bar drawn with `CustomPainter`
- `lib/widgets/server_tile.dart` - one server row (Row)
- `lib/widgets/alert_tile.dart` - one alert row (Row + Column)
- `lib/widgets/divided_list.dart` - scrollable list with separators (Column)
- `lib/widgets/line_chart.dart` - line chart (grid, labels, lines) drawn with `CustomPainter`
- `lib/widgets/chart_legend.dart` - chart legend (Row)
- `lib/widgets/usage_graph.dart` - body of the CPU / GPU card (Column: legend + chart)
- `lib/models/server.dart` - server model and starting values
- `lib/models/alert.dart` - alert model and starting alerts
- `lib/models/usage_sample.dart` - CPU / GPU usage sample and tick interval