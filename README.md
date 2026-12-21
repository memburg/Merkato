# Merkato

Multi-alphabet Esperanto converter. Convert between Esperanto, Cyrillic, Georgian, and X-system (x-suffix) notations in real-time.

## Build

```bash
nvm use 24
npm install
npm run build
```

## Usage

Open `index.html` in browser.

## Development

Edit `src/app.coffee`, then run `npm run build` to compile to JavaScript.

## About

This project was originally created by Ramb Memburg. In December 2026, it was reworked as a test of using a local Qwen model (`unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_XL`, running on a Mac Mini with M4 chip and 16GB RAM) as a tool for working on an older project. Qwen created the base rework, including CoffeeScript optimization, Bootstrap removal, accessibility improvements, and the initial airport-signage redesign. DeepSeek then improved everything else: conversion fixes, editing and persistence features, accessibility hardening, the Midnight Terminal palette, responsive full-height layout, synchronized scrolling, word highlighting, tests, and documentation.