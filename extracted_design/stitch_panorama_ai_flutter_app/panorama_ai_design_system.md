---
name: "PANORAMA AI"
description: "Minimalist, sleek, futuristic dark-first design system for a Computer Vision Panorama Stitching mobile application."
---

## Overview

PANORAMA AI embodies a minimalist, sleek, and futuristic aesthetic inspired by Linear, Apple Photos, and Arc Browser. Designed primarily for dark mode, it pairs deep onyx canvases with frosted-glass overlays, hairline luminous borders, and precision indigo-to-purple and cyan accents that highlight computer vision telemetry without distracting from panoramic imagery.

- **Target Audience:** Mobile photographers, landscape creators, architects, and computer vision enthusiasts.
- **Design Style:** Dark-first Glassmorphism & Minimalism — translucent surfaces (`BackdropFilter`), subtle `1px` borders (`rgba(255,255,255,0.08)`), smooth gradient CTAs, and crisp typographic hierarchy.

## Colors

The palette is anchored in deep **Onyx** (`#0D0F12`) and **Dark Slate** (`#161920`) surfaces to make high-resolution panoramic photography pop without halation. **Electric Indigo** (`#6366F1`) to **Vibrant Purple** (`#8B5CF6`) powers primary actions and gradients, while **Cyan Neon** (`#06B6D4`) signals active computer vision processing, keypoint detection, and stitching telemetry.

- **Primary & Brand Accents:** `electric-indigo` (`#6366F1`) and `vibrant-purple` (`#8B5CF6`) for gradient CTAs and active states; `primary` (`#4F46E5`) for high-contrast solid interactive surfaces with `#FFFFFF` text.
- **Secondary Accent:** `cyan-neon` (`#06B6D4`) for stitching progress, homography overlays, and processing indicators.
- **Semantic Status:** `success` (`#10B981`) for online server connection and completed exports, `warning` (`#F59E0B`) for low-overlap warnings, `error` (`#EF4444`) for failed stitches or destructive actions.

```yaml
colors:
  electric-indigo: "#6366F1"
  vibrant-purple: "#8B5CF6"
  cyan-neon: "#06B6D4"
  onyx: "#0D0F12"
  dark-slate: "#161920"
  success: "#10B981"
  warning: "#F59E0B"
  error: "#EF4444"
  surface: "#0D0F12"
  on-surface: "#FFFFFF"
  surface-container: "#161920"
  on-surface-container: "#FFFFFF"
  surface-container-high: "#1E222B"
  on-surface-variant: "#94A3B8"
  outline: "#64748B"
  outline-variant: "#262B36"
  primary: "#4F46E5"
  on-primary: "#FFFFFF"
  primary-container: "#2F2EBE"
  on-primary-container: "#E1E0FF"
  secondary: "#06B6D4"
  on-secondary: "#001F26"
```

## Typography

A dual-sans + monospace pairing balances geometric precision with mobile legibility. **Plus Jakarta Sans** drives display and headline roles with tight tracking, **Inter** handles UI labels and body copy, and **JetBrains Mono** renders backend URLs, keypoint counts, and pixel dimensions with `tabular-nums`.

```yaml
typography:
  display-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: -0.75px
  display-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.35px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.25px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.6px
  mono-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first fluid grid built on a strict `4px` / `8px` spacing scale. Screen content uses `20px` horizontal page padding (`page-margin`) with `16px`–`24px` vertical section rhythm, and reserves `96px` bottom clearance for the floating glass navigation dock.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 20px
```

## Elevation & Depth

Depth is achieved through tonal layering (`onyx` `#0D0F12` -> `dark-slate` `#161920` -> `surface-container-high` `#1E222B`), frosted-glass overlays (`backdrop-blur-xl` on translucent dark slate), and `1px` luminous hairline borders (`border-white/10`). Floating navigation docks and primary CTAs carry soft indigo-tinted ambient shadows.

## Shapes

Generous rounded corners create a tactile, modern mobile feel: `16px` (`lg`) for input fields, stat cards, and image thumbnails; `20px`–`24px` (`xl`) for hero banners, bottom sheets, and floating navigation docks; `9999px` (`full`) for pills, status badges, and circular icon buttons.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 20px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions feel crisp and responsive with subtle scale feedback (`active:scale-[0.98]`) and haptic-like spring curves. State transitions settle in `150ms`, while bottom sheets and processing overlays decelerate smoothly over `250ms`.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 250ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone:** Confident, concise, and technical-yet-approachable (e.g., "Detecting Feature Keypoints (ORB/SIFT)..." instead of "Working on it!").
- **Capitalisation:** Sentence case for descriptions and hints; Title Case for screen titles, section headers, and primary action buttons ("Start Stitching", "Stitch Images Now").
- **Numbers & Telemetry:** Always use `tabular-nums` for processing times (`1.8s`), resolution badges (`4K`, `8K`), keypoint counts (`2,480 pts`), and storage metrics (`142 MB`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
