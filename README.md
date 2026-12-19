# Alphabet Box 2.0 — DOS Dictionary Edition

A retro 16-bit DOS word-catching game, based on **Alphabet Box** for Glyphjet OS. The games takes up 3.6mb on your hard drive.

**Dictionary Edition** picks randomly from **111,493 unique word puzzles** extracted from the supplied English dictionary. Catch the falling yellow letters needed to reveal the mystery word while avoiding red `O` bombs.

> **DOS build status:** The provided `ALPHABET.EXE` is a 16-bit DOS MZ executable assembled for 386-class DOS systems. The game has not yet been verified running in DOS.

## Download and install

The game distribution requires **both `ALPHABET.EXE` and `WORDS.DAT`**, located in the same directory. The complete original distribution is named `Alphabet-Box-Dictionary-DOS.zip`.

1. Unzip the game into a DOS folder, such as `C:\ALPHABET`.
2. In DOS or DOSBox, change to that folder.
3. Run `ALPHABET.EXE` (or `PLAY.BAT`).
4. Keep `WORDS.DAT` beside the executable: the game reads it at runtime.

**Controls:** Left/Right arrows or A/D to move; Enter starts/replays; Q or Esc exits.

**Gameplay:** Catch the required letters; duplicates are needed for repeated letters in the answer. Avoid bombs. Solve the word to win a round.

## Files

| File | Purpose |
|---|---|
| `ALPHABET.EXE` | Standalone 16-bit DOS MZ executable |
| `WORDS.DAT` | Fixed-length 32-byte dictionary records (111,493 entries) |
| `ALPHABET.BAS` | Microsoft QBasic source |
| `ALPHABET.TXT` | Plain-text copy of the QBasic source |
| `ALPHABET.S` | 16-bit x86 assembly source used for the EXE |
| `PLAY.BAT` | DOS startup command |
| `README.TXT` | Original DOS notes |

## Dictionary format

Each word occupies exactly **32 bytes**, uppercase ASCII letters followed by NUL bytes. Entries were deduplicated; punctuation, digits and spaces were removed. Lengths are up to 22 letters. The game requires an external dictionary; it does not contain all the words inside the EXE.

## Documentation

Browse [the documentation](docs/Home.md), [installation](docs/Installation.md), [gameplay](docs/Gameplay.md), and [dictionary format](docs/Dictionary.md).

## Screenshots

<img width="637" height="431" alt="Alphabet Box Dos Edition" src="https://github.com/user-attachments/assets/2cc5f0c0-e529-450e-9343-804da2742242" />


## Credits

Alphabet Box / Glyphjet OS concept and DOS Dictionary Edition: Michael Mangine.

No software warranty is provided. Dictionary content licensing should be reviewed before third-party redistribution.
