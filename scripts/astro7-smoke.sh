#!/usr/bin/env bash
# Builds two throwaway sites against Astro 7 using this checkout of the theme:
# a plain Astro site that imports the theme CSS, and a Starlight site that uses the preset.
set -euo pipefail
THEME_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"

mkdir -p "$WORK/plain/src/pages" && cd "$WORK/plain"
cat > package.json <<'JSON'
{ "name": "plain-smoke", "private": true, "type": "module" }
JSON
npm install --no-audit --no-fund astro@^7 "$THEME_DIR"
cat > src/pages/index.astro <<'ASTRO'
---
import '@wyre-ai/astro-theme/styles';
---
<html><body><h1>WYRE theme on Astro 7</h1></body></html>
ASTRO
npx astro build

mkdir -p "$WORK/starlight/src/content/docs" && cd "$WORK/starlight"
cat > package.json <<'JSON'
{ "name": "starlight-smoke", "private": true, "type": "module" }
JSON
npm install --no-audit --no-fund astro@^7 @astrojs/starlight@latest "$THEME_DIR"
cat > astro.config.mjs <<'MJS'
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { wyreStarlightPreset } from '@wyre-ai/astro-theme/preset';
export default defineConfig({ integrations: [starlight({ title: 'Smoke', ...wyreStarlightPreset })] });
MJS
cat > src/content.config.ts <<'TS'
import { defineCollection } from 'astro:content';
import { docsLoader } from '@astrojs/starlight/loaders';
import { docsSchema } from '@astrojs/starlight/schema';
export const collections = { docs: defineCollection({ loader: docsLoader(), schema: docsSchema() }) };
TS
printf -- '---\ntitle: Home\n---\nSmoke test.\n' > src/content/docs/index.md
npx astro build
echo "astro7 smoke ok"
