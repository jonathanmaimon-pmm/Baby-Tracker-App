export const colors = {
  // Backgrounds
  background: '#FFF9F0',       // Soft warm cream
  surface: '#FFFFFF',          // White cards/surfaces
  surfaceMuted: '#F5F0E8',    // Slightly darker cream for sections

  // Primary accents — calm, muted palette
  sage: '#8FA68E',             // Muted sage green — primary accent
  sageDark: '#6B8B6A',        // Darker sage for pressed states
  sageLight: '#C5D5C4',       // Light sage for backgrounds

  lavender: '#A594C0',        // Muted lavender — secondary accent
  lavenderDark: '#8A78A8',    // Darker lavender
  lavenderLight: '#D4CBE5',   // Light lavender for backgrounds

  // Text
  textPrimary: '#2D2A26',     // High-contrast warm dark
  textSecondary: '#6B6560',   // Medium contrast for secondary info
  textTertiary: '#9E9890',    // Low contrast for hints/timestamps

  // Semantic
  success: '#7CAA7C',         // Soft green
  warning: '#D4A76A',         // Warm amber
  error: '#C47070',           // Muted red
  info: '#7BA3C4',            // Soft blue

  // Borders
  border: '#E8E2D8',          // Warm light border
  borderFocus: '#8FA68E',     // Sage for focused elements

  // Misc
  overlay: 'rgba(45, 42, 38, 0.4)',
} as const;
