## Purpose

Enumerates the picker's entries by walking the password store,
skipping dot-directories, caching the result between opens, and
scanning asynchronously on the first open.

## ADDED Requirements

### Requirement: Listing skips dot-directories
The system SHALL enumerate password entries by walking the store and
skipping any directory whose name begins with a dot (e.g. `.git`).

#### Scenario: Dot-directories are excluded
- **WHEN** the picker enumerates entries
- **THEN** entries under dot-directories are not listed
- **AND** entries directly in the store, including nested
  subdirectories, are listed

### Requirement: Listing is cached between opens
Once the entry list is computed, the system SHALL reuse it on
subsequent opens instead of rescanning the store.

#### Scenario: Cached list reused
- **WHEN** the picker opens and a cached list exists
- **THEN** the cached list is shown without rescanning the store

### Requirement: Cache is invalidated on mutations
When an entry is inserted, updated, renamed, or deleted, the system
SHALL invalidate the cached list so the next open reflects the change.

#### Scenario: Mutation refreshes the list
- **WHEN** an entry is inserted, updated, renamed, or deleted
- **THEN** the cached list is invalidated
- **AND** the next picker open shows the changed set of entries

### Requirement: First scan is non-blocking
When no cached list exists, the system SHALL scan asynchronously so
the picker appears immediately and fills in as entries are found.

#### Scenario: Picker opens before the scan finishes
- **WHEN** the picker opens with no cached list
- **THEN** the picker is shown immediately
- **AND** entries appear as the scan finds them
