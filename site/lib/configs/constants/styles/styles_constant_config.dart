/// The values the styles of the site share, named by their role and not by
/// their value. The colours follow the reader's system, or the theme the
/// reader chose: each one is a CSS variable, whose light and dark values are
/// here too and which `app/` declares once.
abstract final class StylesConstantConfig {
  /// The page.
  static const bg = 'var(--bg)';

  /// A surface over the page: the sidebar on hover, a table's header.
  static const bgSoft = 'var(--bg-soft)';

  /// Behind code.
  static const bgCode = 'var(--bg-code)';

  /// The text.
  static const fg = 'var(--fg)';

  /// Text that says less: the sidebar, a quote.
  static const fgSoft = 'var(--fg-soft)';

  /// Text that says least: a label, a caption.
  static const fgFaint = 'var(--fg-faint)';

  /// Borders and rules.
  static const line = 'var(--line)';

  /// The colour of the fox: links, what is active.
  static const accent = 'var(--accent)';

  /// Behind what is active.
  static const accentSoft = 'var(--accent-soft)';

  /// The text over the accent.
  static const onAccent = 'var(--on-accent)';

  /// The alerts of the Markdown, by kind.
  static const note = 'var(--note)';
  static const tip = 'var(--tip)';
  static const important = 'var(--important)';
  static const warning = 'var(--warning)';
  static const caution = 'var(--caution)';

  /// The height of the top bar.
  static const topbar = 'var(--topbar)';

  /// The text and the code.
  static const sans = 'var(--sans)';
  static const mono = 'var(--mono)';

  /// What each variable is worth in the light theme.
  static const light = {
    '--bg': '#ffffff',
    '--bg-soft': '#f6f7f9',
    '--bg-code': '#1e1e1e',
    '--fg': '#1d2127',
    '--fg-soft': '#4f5866',
    '--fg-faint': '#6e7781',
    '--line': '#e2e5ea',
    '--accent': '#c2410c',
    '--accent-soft': '#fff1e8',
    '--on-accent': '#fff',
    '--note': '#2563eb',
    '--tip': '#15803d',
    '--important': '#7c3aed',
    '--warning': '#b45309',
    '--caution': '#b91c1c',
    '--topbar': '3.5rem',
    '--sans': 'system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif',
    '--mono': 'ui-monospace, SFMono-Regular, "Cascadia Code", Consolas, "Liberation Mono", monospace',
  };

  /// What changes in the dark theme.
  static const dark = {
    '--bg': '#111317',
    '--bg-soft': '#1a1d23',
    '--bg-code': '#1a1d23',
    '--fg': '#e6e8eb',
    '--fg-soft': '#b3b9c2',
    '--fg-faint': '#8a929d',
    '--line': '#2c313a',
    '--accent': '#fb923c',
    '--accent-soft': '#2a1d14',
    '--on-accent': '#1a1206',
    '--note': '#60a5fa',
    '--tip': '#4ade80',
    '--important': '#a78bfa',
    '--warning': '#fbbf24',
    '--caution': '#f87171',
  };

  /// The widths where the page changes: without the table of contents,
  /// without the sidebar beside the text, and a phone.
  static const wide = '(max-width: 75rem)';
  static const narrow = '(max-width: 52rem)';
  static const phone = '(max-width: 46rem)';

  /// The reader's settings: a dark theme, and less motion.
  static const darkScheme = '(prefers-color-scheme: dark)';
  static const stillMotion = '(prefers-reduced-motion: reduce)';
}
