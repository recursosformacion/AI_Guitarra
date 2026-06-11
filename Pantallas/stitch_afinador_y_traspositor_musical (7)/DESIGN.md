---
name: Obsidian Resonance
colors:
  surface: '#131313'
  surface-dim: '#131313'
  surface-bright: '#393939'
  surface-container-lowest: '#0e0e0e'
  surface-container-low: '#1c1b1b'
  surface-container: '#201f1f'
  surface-container-high: '#2a2a2a'
  surface-container-highest: '#353534'
  on-surface: '#e5e2e1'
  on-surface-variant: '#bfc7d4'
  inverse-surface: '#e5e2e1'
  inverse-on-surface: '#313030'
  outline: '#89919d'
  outline-variant: '#404752'
  surface-tint: '#9ecaff'
  primary: '#9ecaff'
  on-primary: '#003258'
  primary-container: '#2196f3'
  on-primary-container: '#002c4f'
  inverse-primary: '#0061a4'
  secondary: '#7dffa2'
  on-secondary: '#003918'
  secondary-container: '#05e777'
  on-secondary-container: '#00622e'
  tertiary: '#fabd00'
  on-tertiary: '#3f2e00'
  tertiary-container: '#b98b00'
  on-tertiary-container: '#392900'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#d1e4ff'
  primary-fixed-dim: '#9ecaff'
  on-primary-fixed: '#001d36'
  on-primary-fixed-variant: '#00497d'
  secondary-fixed: '#62ff96'
  secondary-fixed-dim: '#00e475'
  on-secondary-fixed: '#00210b'
  on-secondary-fixed-variant: '#005226'
  tertiary-fixed: '#ffdf9e'
  tertiary-fixed-dim: '#fabd00'
  on-tertiary-fixed: '#261a00'
  on-tertiary-fixed-variant: '#5b4300'
  background: '#131313'
  on-background: '#e5e2e1'
  surface-variant: '#353534'
typography:
  display-note:
    fontFamily: Inter
    fontSize: 84px
    fontWeight: '800'
    lineHeight: 84px
    letterSpacing: -0.04em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-mono:
    fontFamily: JetBrains Mono
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.05em
  button-text:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  base-unit: 4px
  margin-page: 20px
  gutter: 12px
  touch-target-min: 44px
---

## Brand & Style

This design system is engineered for the high-pressure environment of the stage and the focused atmosphere of the studio. It prioritizes instant legibility, ergonomic control, and a technical aesthetic that resonates with musicians.

The design style is **Minimalist Dark-Mode with Technical Glassmorphism**. By utilizing an obsidian-base palette, the interface recedes into the background, allowing critical pitch data and musical notations to command the user's focus. High-contrast "Electric" accents provide immediate status communication, while subtle glassmorphic layers and blurs give the interface a sense of depth and physical precision without distracting from the core utility.

## Colors

The palette is anchored in a deep charcoal and obsidian foundation to minimize light bleed and eye strain in dim environments. 

- **Primary (Electric Blue):** Used for interactive UI elements, sliders, and active navigational states.
- **Success (Neon Green):** Exclusively reserved for "In-Tune" states and positive confirmations.
- **Warning (Amber):** Used for "Out-of-Tune" states and cautionary feedback.
- **Surface Tiers:** 
  - `Base`: #121212 (The background)
  - `Elevated`: #1E1E1E (Cards and containers)
  - `Overlays`: Semi-transparent layers for glassmorphic effects.

## Typography

Typography is treated as a functional data-visualization tool. 

- **Display Note:** A massive, extra-bold weight of **Inter** is used for the current pitch/note name, ensuring it is readable from several feet away (e.g., a guitarist looking down at their phone on the floor).
- **JetBrains Mono:** Introduced for secondary labels, frequency values (Hz), and technical metadata to reinforce the "precision tool" aesthetic.
- **Hierarchy:** All body copy uses **Inter** for its neutral, highly legible character. High contrast between weights (Bold vs Regular) is used instead of varied colors to maintain clarity.

## Layout & Spacing

The layout follows a **Fluid Grid** model optimized for one-handed mobile use. 

- **Safe Zones:** Generous margins of 20px ensure UI elements are not obscured by phone cases or the user's grip.
- **Rhythm:** A 4px baseline grid governs all vertical and horizontal rhythm. 
- **Touch Targets:** As musicians often have calloused or busy hands, all interactive elements maintain a minimum 44px hit area.
- **Transposition Ruler:** The ruler component spans the full width of the screen with horizontal scrolling, utilizing 12px gutters between musical intervals.

## Elevation & Depth

This design system uses **Glassmorphism and Tonal Layers** to establish hierarchy.

- **Background:** Pure obsidian (#121212).
- **Interactive Surfaces:** Elements like the Transposition Ruler use a semi-transparent background with a subtle **Backdrop Blur (12px-20px)** and a 1px inner border (low-opacity white) to simulate "frosted glass."
- **Shadows:** Avoid heavy dropshadows. Instead, use a subtle 10% opacity primary-colored outer glow for "In-Tune" states to make the UI appear as if it is emitting light.
- **Sliders:** The thumb of the slider uses a more opaque glass effect to distinguish it from the track.

## Shapes

The shape language is **Technical and Soft-Geometric**. 

A consistent corner radius of `0.25rem` (Soft) is applied to buttons and input fields to maintain a professional, tool-like appearance. Larger containers like cards may use `0.5rem` (rounded-lg) for better visual grouping. This "Soft" approach balances the aggressive nature of the dark mode with a refined, modern feel.

## Components

- **Buttons:** Primary buttons use a solid Electric Blue fill with white text. Secondary buttons use an outlined style with 1px borders.
- **The Tuner Needle:** A high-precision line using the Neon Green (Success) or Amber (Warning) colors. The needle should feature a subtle gradient trail to indicate movement speed.
- **Transposition Ruler:** A horizontally scrolling component. Intervals are marked with vertical ticks. The "Current Key" is highlighted using a glassmorphic pill shape.
- **Chips/Badges:** Small, technical indicators (e.g., "Flat," "Sharp," "Standard E") use JetBrains Mono for text and a dark, low-contrast background.
- **Input Fields:** For manual frequency entry, use a dark-filled style (#1E1E1E) with a bottom-border that glows Electric Blue when focused.
- **Cards:** Used for tuning presets. Use a subtle gradient (dark gray to obsidian) and a 1px border to separate content from the base background.