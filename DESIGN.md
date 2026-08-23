---
name: Game Arcade
description: A tactile, premium iOS-first mini-game arcade and logic puzzle suite.
colors:
  primary: "#8F7A66"
  accent-gold: "#EDC22E"
  accent-blue: "#2E66FF"
  accent-coral: "#FF4838"
  bg-canvas: "#F7F5F0"
  bg-surface: "#FAF8EF"
  bg-card: "#FFFFFF"
  board-wood: "#F3EDE2"
  border-subtle: "#EADBCE"
  text-primary: "#2C2825"
  text-secondary: "#776E65"
  text-light: "#F9F6F2"
typography:
  display:
    fontFamily: ".SF Pro Display, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "52px"
    fontWeight: 900
    lineHeight: 1.0
    letterSpacing: "-1px"
  headline:
    fontFamily: ".SF Pro Display, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "28px"
    fontWeight: 900
    lineHeight: 1.15
    letterSpacing: "-0.8px"
  title:
    fontFamily: ".SF Pro Display, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "20px"
    fontWeight: 800
    lineHeight: 1.25
    letterSpacing: "-0.5px"
  body:
    fontFamily: ".SF Pro Text, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "14px"
    fontWeight: 500
    lineHeight: 1.45
    letterSpacing: "normal"
  label:
    fontFamily: ".SF Pro Text, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "11px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "1.0px"
rounded:
  sm: "6px"
  md: "12px"
  lg: "16px"
  xl: "20px"
  full: "9999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "20px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.text-light}"
    rounded: "{rounded.md}"
    padding: "12px 24px"
  button-ghost:
    backgroundColor: "{colors.bg-card}"
    textColor: "{colors.text-secondary}"
    rounded: "{rounded.md}"
    padding: "8px 14px"
  card-game:
    backgroundColor: "{colors.bg-card}"
    textColor: "{colors.text-primary}"
    rounded: "{rounded.xl}"
    padding: "16px"
---

# Design System: Game Arcade

## Overview

**Creative North Star: "The Tactile Apple Arcade"**

Game Arcade embodies the warmth and tactility of physical board games combined with the razor-sharp refinement of Apple's Human Interface Guidelines. Surfaces feel like archival paper, sun-warmed wood, and ceramic game pieces rather than cold synthetic glass. Every move, swipe, and merge responds with subtle physical spring and natural overshoot curves.

The interface prioritizes restful clarity: plenty of breathing space, soft natural light, quiet borders, and deliberate punchy accents only where player attention belongs (golden 2048 milestones, electric blue and coral player pieces, and triumphant victory glows).

**Key Characteristics:**
- **Organic Warmth**: Ivory canvases (`#F7F5F0`), toasted almond cards, and biscuit hairline borders (`#EADBCE`).
- **Tactile Weight**: Micro-interactions with physical spring bounces (`Curves.easeOutBack`) and 200ms snappy state transitions.
- **Visual Restraint**: High contrast reserved strictly for game pieces; structural controls recede gracefully into the warm background.

## Colors

The palette draws from natural materials: sun-cured beechwood, warm clay, and vibrant lacquer game markers.

### Primary
- **Roasted Walnut** (`#8F7A66`): The primary actionable brand color for buttons, core CTAs, and active pill selections.

### Secondary
- **Sunburst Gold** (`#EDC22E`): Milestone accent for 2048 hero banners, high-score trophies, and victory glows.
- **Electric Blue** (`#2E66FF`): Signature identifier for Player X in Caro and interactive focus rings.
- **Coral Flame** (`#FF4838`): Signature identifier for Player O / Bot AI in Caro.

### Neutral
- **Canvas Ivory** (`#F7F5F0`): Global screen background creating a warm, non-glare foundation.
- **Paper White** (`#FFFFFF`): High-elevation card and modal surface.
- **Warm Wood** (`#F3EDE2`): Traditional tactile playing surface for board games.
- **Charcoal Ink** (`#2C2825`): Primary high-contrast typography and display headings.
- **Warm Taupe** (`#776E65`): Secondary descriptive text and inactive icon states.
- **Biscuit Border** (`#EADBCE`): Delicate 1px structural framing.

### Named Rules
**The Material Restraint Rule.** Never use pure pitch black (`#000000`) or sterile cool blue-gray. All neutrals must carry a hint of warm cream/umber to preserve the organic physical feeling.

## Typography

**Display Font:** .SF Pro Display (Apple System Font)
**Body Font:** .SF Pro Text (Apple System Font)

**Character:** Confident, legible, and authoritative with tight tracking on bold titles and open breathing room on explanatory body copy.

### Hierarchy
- **Display** (Heavy 900, 52px, line-height 1.0, tracking -1.0px): Hero game numbers ("2048") and milestone banners.
- **Headline** (Heavy 900, 28px, line-height 1.15, tracking -0.8px): Screen titles ("Select Game", "Caro (Gomoku)").
- **Title** (Bold 800, 18px–20px, line-height 1.25, tracking -0.5px): Card headings and modal titles.
- **Body** (Medium 500 / SemiBold 600, 13px–14px, line-height 1.45): Instruction copy, status labels, and button labels.
- **Label** (Bold 700, 10px–11px, tracking +1.0px, uppercase): Section headers ("GAME ARCADE", "SCORE", "BEST", "FEATURED").

### Named Rules
**The Number Weight Rule.** All game scores, timer values, and tile numerals must use heavy font weight (≥800) with tabular/proportional figures to feel solid and substantial.

## Layout

- **Grid Geometry**: 2-column responsive adaptive cards on mobile (`childAspectRatio: 0.88`, `crossAxisSpacing: 14px`).
- **Safe Inset**: 16px to 20px horizontal screen margins with comfortable top/bottom breathing room for iOS Home Indicator and Dynamic Island.
- **Square Game Surfaces**: Playing boards (2048 4x4, Caro 15x15) always maintain a 1:1 aspect ratio centered in the remaining viewport height.

## Elevation & Depth

Surfaces rely on **Tonal Layering with Soft Ambient Elevation** rather than harsh directional dropshadows.

### Shadow Vocabulary
- **Ambient Card** (`box-shadow: 0 4px 12px rgba(0, 0, 0, 0.04)`): Baseline resting elevation for game collection tiles and status pills.
- **Lifted Surface** (`box-shadow: 0 8px 20px rgba(0, 0, 0, 0.08)`): Raised board containers and interactive modals.
- **Spotlight Glow** (`box-shadow: 0 8px 20px rgba(237, 194, 46, 0.35)`): Vibrant chromatic halo under the 2048 featured hero banner.
- **Piece Aura** (`box-shadow: 0 0 10px rgba(255, 215, 0, 0.6)`): Victory winning-line glow and golden milestone pieces.

### Named Rules
**The Grounded Rest Rule.** Controls and cards sit comfortably on the warm canvas. Shadows are soft and diffused, expanding only on interactive hover, touch press, or victory states.

## Shapes

- **Continuous iOS Corners**: Heavy use of Apple-style squircle radii (`20px` for cards, `12px–14px` for buttons, `8px` for inner tiles).
- **Hairline Framing**: Structural containers use 1px to 1.5px borders in Biscuit (`#EADBCE`) to define bounds without visual clutter.
- **Circular Indicators**: Turn indicators, player avatars, and star points strictly use clean geometry (`shape: BoxShape.circle`).

## Components

### Primary Button
- **Shape**: Rounded rectangle (12px–14px radius).
- **Style**: Solid Roasted Walnut (`#8F7A66`), crisp white text, bold weight (700).
- **Feedback**: Subtle scale down on tap with instantaneous response.

### Game Card (Hub Grid)
- **Shape**: Smooth squircle (20px radius), 1px Biscuit border (`#EADBCE`).
- **Background**: Pure Paper White (`#FFFFFF`).
- **Content Structure**: Top row with category icon container (12px radius, 15% tinted bg) and status badge (`PLAY` in apple green or `SOON` in neutral gray); bottom row with game title, descriptive tagline, and personal best stat.

### Board Viewport
- **Shape**: Deep squircle (20px radius), 2px wood-tone border (`#D4C5B0`).
- **Interaction**: Built on `InteractiveViewer` with smooth pinch-to-zoom (0.7x to 2.5x) and boundary padding.

### Navigation Pill
- **Shape**: Full pill (9999px radius), Paper White background, hairline border (`#EADBCE`).
- **Left Icon**: Cupertino chevron or trophy.
- **Right Content**: Bold title text in Charcoal (`#2C2825`).

## Do's and Don'ts

### Do:
- **Do** use `CupertinoPageRoute` or iOS system push/pop transitions for all screen navigations.
- **Do** wrap primary action buttons in `InkWell` or `GestureDetector` with clear touch targets (≥44pt).
- **Do** preserve the warm canvas background (`#F7F5F0`) across all sub-screens.
- **Do** use `Curves.easeOutBack` for piece spawn and tile merge animations to deliver physical delight.

### Don't:
- **Don't** introduce harsh cool grays (`#E5E7EB`) or blue-tinted dark backgrounds.
- **Don't** use sharp unrounded 0px corners anywhere in the UI.
- **Don't** place text directly over complex photo backgrounds without an opaque warm scrim.
- **Don't** block user gestures during non-critical animations.
