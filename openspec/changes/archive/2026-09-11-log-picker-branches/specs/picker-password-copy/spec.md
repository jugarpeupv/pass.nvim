## ADDED Requirements

### Requirement: <C-p> copies the full entry
While the password picker is open, the system SHALL copy the full content
(including any additional lines) of the selected entry to the clipboard
when `<C-p>` is pressed, preserving the existing all-lines copy behavior.

#### Scenario: Full entry is copied with <C-p>
- **WHEN** the user presses `<C-p>` in the picker with an entry selected
- **THEN** the full content of that entry is copied to the clipboard

## MODIFIED Requirements

### Requirement: Picker remains open after copying
After either `<CR>` or `<C-p>`, the system SHALL keep the picker open so
the user can continue selecting and copying entries.

#### Scenario: Picker stays open after copy
- **WHEN** the user presses `<CR>` or `<C-p>` in the picker
- **THEN** the picker stays open
- **AND** the copied content is available on the system clipboard

## REMOVED Requirements

### Requirement: <C-b> copies the full entry
While the password picker is open, the system SHALL copy the full content
(including any additional lines) of the selected entry to the clipboard
when `<C-b>` is pressed, preserving the existing all-lines copy behavior.

#### Scenario: Full entry is copied with <C-b>
- **WHEN** the user presses `<C-b>` in the picker with an entry selected
- **THEN** the full content of that entry is copied to the clipboard

**Reason**: `<C-b>` is reassigned to open the branches picker from the
git log picker; copy-all moves to the free `<C-p>`.
**Migration**: Press `<C-p>` to copy the full entry.
