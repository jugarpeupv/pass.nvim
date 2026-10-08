## MODIFIED Requirements

### Requirement: Title shows key legend
When the password picker opens, the system SHALL include a key legend
in the picker title naming the main actions and their keys.

#### Scenario: Legend visible on open
- **WHEN** the user opens the password picker
- **THEN** the picker title names the keys `<CR>`, `<C-x>`, `<C-e>`,
  `<C-i>`, `<C-l>`, `<C-s>`, `<C-o>`, `<C-p>`, and `<C-b>` alongside
  their actions
