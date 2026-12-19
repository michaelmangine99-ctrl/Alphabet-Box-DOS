# Word Database

The game uses `WORDS.DAT`, with **111,493 unique entries** extracted from the supplied `azdictionary.zip`.

Each entry is one 32-byte fixed-length record: uppercase ASCII A-Z letters, then zero-byte padding. There are no separators between records. The game's random selection chooses a record index and reads 32 bytes.

The database is **3,567,776 bytes** in size. The conversion removed punctuation, whitespace and numerals and deduplicated normalized entries. The conversion is therefore not a verbatim copy of all dictionary definitions.

Keep this file in the same current working directory as `ALPHABET.EXE`.
