# Candidates: LibKa0s v1.150.0 -> v1.151.0

Read from the library's `CHANGELOG.md` block v1.151.0, its *What a consumer owes* line, and the Options and Widgets API
documents of the tag.

## A. Delivered by the copy alone

- The rows of Messages › Templates are save boxes: Enter or the Save button stores, the edge and the button's word say
  whether the text is stored, and unsaved text outlives a refresh and a redraw.
- The rows' place for unsaved text needs no `draftKey`. Each path sits in `messages.templates`, and the settings `get`
  answers that table itself (`libs/LibKa0s/Schema.lua:383`, pinned by `tests/test_save_boxes.lua`).

## B. Host change required

| Candidate | Files | Blast radius | State |
|---|---|---|---|
| The addon's own text around those boxes follows the rule (options-ui-§36): the token chips, Escape and Reset templates | `settings/PageEditors.lua` | Changes one act: a token chip no longer stores the message at once | Approved by the owner before this run, see `03_DECISIONS.md` |

`W.SaveBox` and `O.SaveBox` have no box to go on here. The addon builds two text boxes of its own:

- the Edit message box (`modules/DetailCard.lua:744`) is multi-line, has its own Send button, and stores nothing. Exempt,
  by the owner's word too.
- the filter bar's search box (`modules/WindowFilterBar.lua:732`) is a search box. Exempt.

## C. Whole-module adoption

None new. No major was added.

## For the library, not this addon

Two boxes the library draws on this addon's pages store text and are not save boxes: *Import a Pawn scale*
(`libs/LibKa0s/VerdictSettings.lua:516`, Enter alone, with nothing to say so) and the Item lists add box, which keeps a
separate Add button (`libs/LibKa0s/OptionsIds.lua:714`). `libs/` is not edited here.
