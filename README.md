# Audio-reactive Teleprompter

A single-file teleprompter that scrolls as you speak. No build step, no install.

## Run

```bash
./launch.sh
```

This opens `teleprompter.html` in Chrome's app mode, fullscreen. Paste your script, hit **Start**, allow microphone access, and start talking — the script scrolls to follow your voice.

If `launch.sh` isn't executable yet:

```bash
chmod +x launch.sh
```

If you don't have Chrome (or Edge), open `teleprompter.html` directly in Chrome or Edge. Safari is not supported — the Web Speech API only ships in Chromium-based browsers on macOS.

## Microphone permission

The first time you click **Start**, Chrome asks for mic access. If you missed the prompt or denied it:

1. macOS: **System Settings → Privacy & Security → Microphone** — make sure **Google Chrome** is enabled.
2. Chrome: open `chrome://settings/content/microphone` and ensure microphone access isn't blocked for `file://`.
3. Reload the app.

If recognition still won't start, quit Chrome fully (`Cmd-Q`) and relaunch via `./launch.sh`.

## Keyboard shortcuts (in prompter view)

| Key       | Action                       |
|-----------|------------------------------|
| `Space`   | Pause / resume listening     |
| `R`       | Restart from the top         |
| `+` / `=` | Increase font size           |
| `−` / `_` | Decrease font size           |
| `Esc`     | Exit back to the editor      |
| Move mouse| Reveal control overlay (auto-hides after 3s) |

## How the matching works

- Your script is tokenized into lowercase words (punctuation stripped).
- A pointer `currentIndex` tracks how far you've spoken.
- On each recognition update, the last ~6 spoken words are matched against the next ~30 script words using a sliding-window score: aligned matches count double, unaligned matches count once, and a single common word (e.g. "the") isn't enough to advance.
- If you ad-lib past a section, the matcher jumps forward to the latest match it finds.
- If you stop talking, scrolling stops.

You can verify the matcher in Chrome DevTools (open from the prompter view):

```js
const { tokenize, findMatch } = window._teleprompter;
const s = tokenize("The quick brown fox jumps over the lazy dog today");
findMatch(tokenize("the quick brown"), s, 0);     // 2
findMatch(tokenize("over the lazy dog"), s, 2);   // 8 — jumps past skipped words
findMatch(tokenize("blah blah blah"), s, 2);      // 2 — no advance
```

## Notes

- Your script is saved to `localStorage`, so it survives reloads.
- Chrome's speech recognition stops itself every ~60s; the app auto-restarts it transparently.
- Recognition language is `en-US`. To change, edit `r.lang = 'en-US'` in `teleprompter.html`.
