# Changelog

All notable changes to this project will be documented in this file.
Releases before 1.2.0 were made by the original author (kbarni); this
repository is a fork of https://github.com/kbarni/checkers.koplugin.

## [1.5.2] - 2026-12-09

### Changed
- Picks up game-common 1.26.0: countdowns and timers measure fractions of a
  second (a round ends on time), and in the board zoom several short drags
  add up.

## [1.5.1] - 2026-12-09

### Changed
- Picks up game-common 1.25.0: board zoom with clue bands on every side,
  board refreshes through the screen.
- Thick grid lines from the shared Display setting (title-bar menu →
  Display) now reach the board's outer border. Thin grid lines draw exactly
  as before.

## [1.5.0] - 2026-12-09

### Added
- "Suggest a move" in the menu, against the computer on your turn: the
  engine looks for your best move at the Hard level (within its own Hard
  time budget) and frames the piece and the square it should go to, without
  playing it (one jump at a time in a multi-jump). The next move, undo or
  new game clears it.

### Changed
- Picks up game-common 1.24.0: the shared Display setting (larger text,
  thicker grid lines, landscape controls on the left), Records and Daily
  Challenge solves, board zoom where cells are small.


## [1.4.8] - 2026-12-09

### Changed
- Picks up game-common 1.23.0: timers and play time stop while the reader
  sleeps, and a saved game that can no longer be read offers to start a new
  one instead of keeping the game from opening.

## [1.4.7] - 2026-12-09

### Changed
- Picks up game-common 1.22.1: the category table knows the games released
  on 2026-11-30. No change to this game.

## [1.4.6] - 2026-11-30

### Changed
- Picks up game-common 1.22.0: grid topology and hexagon drawing for the new
  board variants, and the Daily Challenge's board of the day. No change to
  this game.

## [1.4.5] - 2026-11-24

### Changed
- Picks up game-common 1.20.0: a deferred action (timer tick, computer's
  move, card flip) no longer runs once the game is closed or a new game has
  started, and the game is saved a few seconds after a move instead of after
  every one, and at once on close, suspend or power-off.

## [1.4.4] - 2026-11-24

### Changed
- Picks up game-common 1.19.0: with the Dashboard installed, the title bar's
  close icon becomes a house that goes back to it.

## [1.4.3] - 2026-11-24

### Changed
- Picks up game-common 1.18.0: a status line cut off with "…" opens in full
  when tapped, so a long hint can be read.

## [1.4.2] - 2026-11-18

### Changed
- Picks up game-common 1.17.0 (a board redraw fix used by chess, binairo and
  tatami; no change in this game).

## [1.4.1] - 2026-11-12

### Changed
- Picks up game-common 1.16.0: games for two readers (new Two readers
  category) and the shared Start / Join dialog.

## [1.4.0] - 2026-11-05

### Changed
- Easy is really easy now: it looks one move ahead with a little variety
  instead of three moves ahead, so it can leave a piece hanging. Measured,
  it now scores a bit under half against a player who just takes the
  best-looking move (it scored 98% before).
- Easy and Medium no longer play the same game twice: a line that beat
  them once will not win every time.
- The levels are now evenly spaced: Medium looks four moves ahead instead
  of five and Hard six instead of seven, so Expert clearly beats Hard
  (about 78% of the points instead of 67%) while Hard still beats Medium
  (about 68%).
- Expert's thinking time is 2.3 s instead of 2.5 s, so its slowest move
  stays under 2.5 s on an e-reader (it reached 2.6 s).

## [1.3.2] - 2026-11-04

### Fixed
- A game no longer crashes when an outdated plugin is installed alongside:
  shared modules left behind by an older plugin are replaced by this
  plugin's own copy instead of being used as they are.

## [1.3.1] - 2026-11-04

### Changed
- Uses less memory: the game loads when you open it, not when KOReader
  starts, so it no longer takes memory or startup time while unplayed.

## [1.3.0] - 2026-11-04

### Changed
- Looks and plays like the other board games of the collection: the shared
  title bar (menu, close), status line and **Undo** button, and **New game**
  in its place once the game is over. Opened from **Tools → Games → Board
  games**, no longer from its own Tools entry.
- The board is drawn for e-ink: flat black and white pieces with a crown on
  kings, the selected piece ringed and its destinations dotted, and the
  squares of the last move (multi-jumps included) shaded.
- The title-bar menu holds New game, Difficulty (Easy, Medium, Hard, Expert),
  Players (1 against the AI, or 2) and, against the AI, Play as Black or
  White; your pieces are at the bottom either way. Rules open from it too.
- Tapping a piece that cannot move says why, including when a capture
  elsewhere is compulsory.
- Undo also works in the middle of a multi-jump, taking back the whole turn.
- In French, Spanish and German.

### Added
- The game in progress, with its undo history, is saved and restored on next
  launch (it used to be lost on exit).

### Removed
- The computer-vs-computer mode. Settings from 1.2.0 carry over (sides become
  players and colour, the four levels stay); a computer-vs-computer setting
  becomes playing Black against the AI.
- The piece icons copied into KOReader's icons folder, and the patch to
  KOReader's buttons they needed.

## [1.2.0] - 2026-11-04

### Changed
- The computer answers in a few seconds at every level on slow e-readers:
  its search now runs on a compact board with move/undo, iterative
  deepening, a transposition table and move ordering, under a per-level time
  budget (Easy 0.5 s, Medium 1 s, Hard 2 s, Expert 2.5 s). Expert used to
  take up to 100 s per move on a desktop (around 40 minutes on a Kobo);
  it now reaches its full depth on about 9 moves in 10 within the budget,
  with no measurable loss of strength.
