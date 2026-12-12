# Repository Guidelines

## Project Structure

- `src/app/` contains the React entry point (`main.tsx`), app shell, and screens. `src/features/` holds feature UI.
- `src/engine/` handles script playback, saves, audio, and all-ages filtering. `src/remake/` contains remaster presentation, media loading, and bilingual text. `src/translation/` handles localization.
- `src/assets/` contains bundled assets and metadata. `public/static/` holds language packs and scene scripts, and `public/icons/` holds app icons.
- `tsukiweb-common/` is the checked-in shared package. `launchers/` contains offline startup scripts and local servers.

## Build and Development

Use Node.js 22.18 or newer, as declared in `package.json`. Run these commands from the repository root.

- `npm install` installs dependencies, including the local `@tsukiweb/common` package.
- `npm start` starts the Vite development server with local asset handling.
- `npm run proxy` starts Vite with remote fallback for configured legacy asset paths.
- `npm run common:check` type-checks the shared package. `npm run build` checks both packages and builds the app into `dist/`.

For full offline playback, merge the media directories from a portable release into `dist/` using the media directories listed in `docs/mobile.md`, then serve it with a launcher.

## Coding Style

Use strict TypeScript, `.tsx` for React components, PascalCase for component names, and camelCase for hooks and helpers. Match the surrounding file’s indentation and punctuation. App files use both tabs and two-space indentation. Use SCSS for styles and preserve the exact case of import paths. The repository has no configured formatter or standalone lint command.

## Testing

The repository has no automated test runner or coverage target. Run `npm run build` and smoke-test the affected flow in a browser. For playback changes, verify the affected scene and its transitions, including all-ages filtering and media playback where relevant. For save changes, exercise save, reload, and `.thfull` export and import. Check offline behavior with the portable media when changing asset loading or launchers.

## Commits and Pull Requests

Use short, descriptive commit subjects. History includes scoped subjects such as `fix(launchers): support Windows 7` and plain descriptions. In pull requests, summarize the change, list verification steps, and link the relevant issue when available. Include screenshots for visible changes and record the OS and browser for platform-specific fixes.

When merging upstream updates, keep the fork’s Android and iOS overview in README.md and maintain installation instructions in docs/mobile.md.
