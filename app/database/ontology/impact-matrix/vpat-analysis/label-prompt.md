## Two-pass mode

The instructions above describe the whole extraction. In this mode part of it is already done.
A first pass copied the report into plain text: the front matter with `[page N]` markers, the
list of tables, and the criterion rows, each with an `id`. Program code has already mapped each
rating to the five template terms. Rows rated Not Applicable or Not Evaluated, and Level AAA
rows, are labelled by rule and are not sent to you.

Your work in this mode:

- Fill `report` from the front matter and the table list, by the rules under "The front page".
  A quote's `page` is the `[page N]` marker it sits under.
- Return one entry in `labels` for every row id you are given, and no others. Each entry holds
  the label fields defined under "The rows". Do not copy the remark back.
- Add to `reading_notes` anything about the report that limits what the review can rely on,
  as you would for the full extraction. The first pass's notes are included for you to keep or
  correct.

The transcription can hold a copying error. When a row reads as though it was cut off or
merged with the next row, say so in `reading_notes` with the row id, and label what is there.
