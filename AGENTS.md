## Responsive Flutter Layout

- Keep a single root ScreenUtilInit around MaterialApp with Size(390, 844)
  in logical pixels, minTextAdapt enabled, and splitScreenMode enabled.
- Compute scaled values inside widget builds after initialization. Use .w for
  horizontal spacing, .r for square visuals and radii, and .sp for explicit
  font sizes. Apply .sp only once if the theme already scales fonts.
- Keep control slots at least 48 by 48 logical pixels. Let containers grow
  with their content and apply SafeArea once per system inset.
- Use local LayoutBuilder constraints with Expanded or Flexible to fit
  content. Reduce spacing before moving content onto another row.
- Preserve Flutter system text scaling and check narrow constraints and
  large text sizes before shipping a screen.

- Reuse the shared styles in lib/Res/app_typography.dart. Apply ScreenUtil
  once to base font sizes and register only the actual weights supplied by
  each font asset.
