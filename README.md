# Portfolio

This repository is rewritten as a Haskell web application. It keeps the portfolio routes, visual assets, public project content, and API surface while replacing the previous Vite/Vue frontend and Elysia backend runtime.

## Run

```bash
cabal update
cabal run portfolio
```

The server listens on `PORT` if set, otherwise `3000`.

## Routes

- `/` - portfolio home page
- `/arcade` - rhythm game page
- `/discord` - Discord status API-compatible JSON response
- `/spotify` - Spotify currently-playing API-compatible JSON response

The live API routes return the same error shape as the previous frontend expected when the required environment variables are missing. This keeps local development usable without private Spotify, Discord, Tachi, or Last.fm credentials.

## Static Assets

Existing portfolio images are served from `public/` so the Haskell rewrite preserves the visible portfolio branding and project artwork without requiring a JavaScript build step.
