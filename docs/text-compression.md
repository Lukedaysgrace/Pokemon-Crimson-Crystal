# Compressed text

Dialogue is stored compressed, which about halves it (386 KB to 197 KB). The method is
from Polished Crystal. Nothing changes in how text is written:

```
MyText:
	text "Text goes here"
	line "as it always has."
	done
```

The text macros (`macros/scripts/text.asm`) collect everything from `text` (or
`text_start`) up to the `@`, `done` or `prompt` that ends it. If it is smaller that way,
they store `<CTXT>` and the compressed text, otherwise the plain text. All of this happens
while the ROM is assembled.

- **Names, menus and descriptions** written with `db` are never compressed. Neither is a
  `line` or `next` after a `db`.
- **Text that code reads by itself**, and not only through `PrintText`, a script command or
  `text_far`, must use `raw_text` or `raw_text_start`. That is the radio's text and the
  Battle Tower room menu's.
- **`PlaceString` does not take compressed text.** It is for `db "...@"` strings. Use
  `PrintText` or `PlaceHLTextAtBC` for `text`.

## Commands

    make check-text     read every text back out of the ROM and compare it with the source
    make text-model     fit the model to all the text there is now

The model never has to be made again: any text can be written with any model. After adding a
lot of text it may save a little more.

## How it works

Text is a string of Huffman codes. Which tree is used depends on the letter before, with
trees of their own for the 32 most common ones. A code stands for one character, for a pair
of letters, or for "the next eight bits are the character". The encoder
(`macros/scripts/compressed_text.asm`) finds the shortest mix of these for each text.

`PlaceCompressedString` (`home/text.asm`) reads one character at a time with
`ReadCompressedChar` (`engine/text/compressed_text.asm`) and places each as a string of its
own, so names, scrolling and `para` work the same as in plain text. A character takes well
under a fiftieth of a frame. What it has to remember is on the stack (`CTEXT_*` in
`constants/text_constants.asm`), as there is almost no HRAM left.
