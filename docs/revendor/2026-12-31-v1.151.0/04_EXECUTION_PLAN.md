# Execution plan

One adoption, in one commit after the re-vendor. All of it is in `settings/PageEditors.lua`.

1. **Token chips.** A chip wrote the whole message to the settings, unsaved typing included. It now only puts its token at
   the cursor, so the box turns unsaved. The case that pinned "stored at once" in `tests/test_settings_pages.lua` now
   pins that a chip stores nothing.
2. **Escape.** The library puts the stored text back, and AceGUI reports that to no callback, so the label's count and the
   preview would keep the text that was dropped. One guarded hook an edit frame repaints both. Its target is cleared when
   the widget is released (options-ui-§19).
3. **Reset templates.** The refresh keeps unsaved text, so the button now drops it first, for those rows.

Cases: `tests/test_save_boxes.lua`, on edit boxes with the input frame the client's have. The profile, Escape and reset
cases were each seen to fail with their line taken out.
