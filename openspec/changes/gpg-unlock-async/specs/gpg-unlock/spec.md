## Purpose

Keeps the password picker responsive by unlocking the store's GPG key
in the background instead of blocking the open, while decrypting
commands still ensure the key is unlocked first.

## ADDED Requirements

### Requirement: Picker open does not block on GPG unlock
Opening the password picker SHALL NOT block waiting for GPG
authentication; the unlock SHALL proceed in the background.

#### Scenario: Picker opens immediately
- **WHEN** the user opens the password picker
- **THEN** the picker is shown without waiting for GPG unlock
- **AND** the unlock prompt, if needed, occurs in the background

### Requirement: Decrypting commands unlock synchronously
Commands that decrypt an entry (`copy`, `edit`, and `insert` with a
path) SHALL ensure the store key is unlocked before decrypting.

#### Scenario: Copy unlocks before decrypting
- **WHEN** the user runs a decrypting subcommand with the key locked
- **THEN** the key is unlocked before the entry is decrypted

### Requirement: Background unlock reports failure
If the background unlock fails, the system SHALL notify the user.

#### Scenario: Unlock failure is reported
- **WHEN** the background unlock does not succeed
- **THEN** the user is notified that the GPG key could not be unlocked
