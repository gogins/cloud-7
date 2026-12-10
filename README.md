# cloud-7

A static web app for algorithmic composition that integrates artificial intelligence, Csound 7, CsoundAC, Strudel, graphics shaders, and MIDI in one page with a menu bar, overlays, and a status bar. The design should use a stylesheet similar to that of cloud-5.

A **piece** is a Csound `.csd` file that embeds dependencies such as JavaScript, WebGL, AI prompts, and other assets for reproducible rendering to Web Audio, MIDI, or soundfile.

Pieces are stored in the user’s local filesystem. There is one **root directory**, and each piece has its own subdirectory. The piece file is named `<title>.<version>.csd`. **New piece** asks for the title and starts at version 1. Later versions use the next number, and the highest number is the current version. Opening a `.csd` saves it into that root as a piece, starting at version 1.

The same static page is served locally or from GitHub Pages, and it works the same way on every platform. Layout, menus, overlays, and editing do not change between desktop, smartphone, and similar devices. Text edit fields should accept voice input. Piece files are ordinary files, so any copy or sync tool can be used to work on the same piece from those platforms.

## Menu bar

Clicking a menu button may toggle visibility of the associated overlay. Opening a submenu hides the other submenus.

| Item | Behavior |
| --- | --- |
| **Controls** | Rightmost, after About. Toggles a dat.gui popup |
| **Pieces** | Toggles a sub-menu bar: New, New version, Open, Save, Save as, Delete |
| **Prompt** | Toggles the prompt overlay |
| **Edit** | Toggles the text editor overlay |
| **Render** | Toggles a sub-menu bar: Play/Pause, Record, MIDI, Stop |
| **Score** | Toggles the score display |
| **Strudel** | Toggles the Strudel overlay |
| **Shader** | Toggles the shader. It stays on the bottom and does not take focus |
| **Log** | Toggles runtime messages |
| **Full screen** | Follows Log. Toggles full screen for the shader canvas and score display |
| **Settings** | Sits at the right, before About. Toggles the settings overlay |
| **About** | Toggles about |

## Overlays

- **Shader** stays on the bottom, never takes focus, and shows through Prompt, Edit, Score, Log, About, and Strudel.
- The active overlay is on top, takes focus, and hides the other content overlays. Pieces and Settings stay up and resize whatever else is open.
- **List of pieces** (left sidebar, folding out). Pieces and Settings take their own width so Prompt, Edit, Score, Strudel, Log, and About stay fully visible beside them.
- **Prompt** (text editor, windowshade pulling down, with Send).
- **Text editor** with its own sub-menu bar (search, search and replace, etc.). Strudel, Prompt, and Edit share one border and margin, and that border stays while the overlay is visible.
- **Score** display.
- **Strudel**. The overlay holds a `strudel-editor`. `strudel`, `csound`, and `CsoundAC` are properties of the page global scope.
- **Settings** (right sidebar, folding out):
  - Root directory
  - Open MIDI with: helper
  - Open soundfile with: helper
  - **Apply** replaces `settings.json` on the local filesystem. Loading the page reads that file.
- **Runtime messages** (Csound and other; a windowshade pulling up).

## Status bar

| Region | Content |
| --- | --- |
| Left | Title |
| Left | Last runtime message |
| Right | Time |
| Right | Stereo levels |

## Changes from cloud-5

Rather than a toolkit with “addons,” cloud-7 should be a **fixed web app** with a flexible layout and some extensibility. What used to be addons are now **embedded in the `.csd` file** and applied to one or more overlays.

Dependencies of cloud-7 should be obtained from CDNs or other online sources the first time, and thereafter served with the page from its cache. **No changes should be made to the code of dependencies**; if that results in a roadblock, identify it.

## Development milestones (proposed)

1. **Shell UI (first milestone)** — One static HTML page (+ CSS modeled on cloud-5) with menu bar, overlay chrome (empty panels), and status bar. No Csound yet. Served locally or from GitHub Pages, the page works the same way on every platform.
2. **Editor + filesystem** — Open/save `.csd` against a chosen root; piece list sidebar; New piece / New version / Delete; settings in `settings.json` on the local filesystem.
3. **Csound 7 play** — `@csound/browser`: Play/Pause/Stop; runtime log; status time and levels.
4. **MIDI** — Companion `.mid` from score notes; download required; optional in-page preview; the same “Open MIDI with” helper on every platform, whether the page is served locally or from GitHub Pages.
5. **Prompt + AI** — Prompt overlay; API key in Settings/`localStorage`; apply model output into the `.csd` / prompt store.
6. **Self-contained pieces** — Pack/unpack deps (`CsFileB` and conventions for JS, prompts, samples); Record to soundfile; the same “Open soundfile with” helper on every platform.
7. **Score + Strudel + Shader** — Wire overlays; piece-embedded scripts drive them instead of cloud-5-style addons.
8. **CsoundAC + polish** — Optional CsoundAC WASM; voice input on text fields; confirm the same behavior on every platform for local and GitHub Pages hosting; CDN→cache dependency strategy.

## Weaknesses, complexity, and simplifications

**Weaknesses / risks**

- **Self-contained `.csd` for everything** (JS, WebGL, samples, prompts) is ambitious; large samples and CDN-cached deps blur “one file = reproducible.” Prefer: runnable core in the `.csd`, optional cache of engine libs in the app’s storage—not inside every piece.
- **CDN then filesystem cache** without patching deps is good, but version pinning, offline-first, and CSP/CORS will need an explicit policy (lockfile of URLs + hashes).
- **“Open with” helpers** always use the same download-and-open action in the page, on every platform and for both local and GitHub Pages hosting. What the operating system does with the file after that handoff is outside the page.
- **Shader as always-on background** plus many overlays can hurt phone performance and battery; allow a “shader off” or static backdrop.
- **Strudel + Csound + MIDI clocks** in one page is historically the hardest integration; keep them optional and start with Csound+MIDI only.
- **Dual editing (Cursor + web)** needs boring on-disk layout and no hidden IndexedDB-only state for the piece itself.

**Excessive complexity to avoid**

- Recreating cloud-5’s addon/plugin architecture.
- Owning a Strudel submodule / marshal-into-`dist` build (cloud-5 pattern).
- Patching vendored dependency source.
- PWA/Tauri in v1.
- Multiple floating editors before one solid Edit + Prompt path works.

**Simplifications**

- Milestone 1 = **one HTML file** (inline or adjacent CSS) as the UI skeleton—agreed.
- Fixed menu; overlays show/hide only—no dynamic addon loading.
- Piece format: directory containing `<title>.<version>.csd` (a new piece is `<title>.1.csd`), plus a `.mid` when MIDI is written. Prompts live in `CsFileB` or `prompt.md` packed on export.
- Dependencies: pin CDN URLs in one `deps.json`; cache in Cache Storage or the root directory’s `.cloud-7/cache/` if File System Access allows.
- Voice input: each text field has a microphone button. Dictation uses the browser’s speech recognition and is written into that field.

**Other suggestions**

- Keep **Cursor and the web UI** on the same directory of piece files.
- Use stylesheet tokens/classes close to cloud-5 so existing users recognize the chrome, but drop toolkit/addon APIs.
- Put **Play and MIDI** on the Render sub-menu early; that loop matters more than Score/Strudel/Shader for daily composing.
- Document one reference `.csd` that embeds a prompt + tiny sample via `CsFileB` and proves round-trip in `@csound/browser` before promising full embedding.

## Related

See also [SIMPLER.md](./SIMPLER.md) for the earlier feasibility notes (static hosting, API keys, Syncthing, `CsFileB`, no paid server).
