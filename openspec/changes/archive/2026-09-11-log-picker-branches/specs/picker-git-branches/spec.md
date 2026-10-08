## Purpose

Lets users return to a branch tip from the git log picker without
leaving Neovim for a terminal git checkout.

## ADDED Requirements

### Requirement: <C-b> opens the branches picker
While the password picker or the git log picker is open, the system
SHALL open the branches picker when `<C-b>` is pressed.

#### Scenario: Branches picker opens from main picker
- **WHEN** the user presses `<C-b>` in the password picker
- **THEN** the branches picker opens listing the store's branches

#### Scenario: Branches picker opens from log
- **WHEN** the user presses `<C-b>` in the git log picker
- **THEN** the branches picker opens listing the store's branches

### Requirement: Confirming a branch restores newest commits
Confirming a branch in the branches picker SHALL check it out,
re-attaching HEAD so the log shows the newest commits again.

#### Scenario: Branch checkout restores tip
- **WHEN** the user confirms a branch in the branches picker
- **THEN** HEAD is re-attached to that branch
- **AND** reopening the log shows commits up to the newest

### Requirement: Log picker title hints <C-b>
The git log picker title SHALL name the `<C-b>` branches action.

#### Scenario: Hint visible on open
- **WHEN** the user opens the git log picker
- **THEN** its title names `<C-b>` for branches
