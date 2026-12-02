# Changelog

All notable changes to this project will be documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Minor features that don't break backwards compatibility are released as patches.

## 0.4.6

### Added

- `LowData.transaction` runs a block in one transaction so writes through several repositories all happen or none do. It takes Sequel's options

## 0.4.5

### Added

- A repository's methods have the Sequel database as the private method `db`, so `LowData.database[:posts]` is `db[:posts]`

## 0.4.4

### Added

- `DataEvent` times each query the database runs in the tree of the request or interval that ran it. LowData adds the `lowdata_events` Sequel extension to its database for this

### Changed

- Needs LowEvent 0.8.6

## 0.4.3

### Added

- Parent tables: a table whose primary key is a foreign key to another table is its child, so rows with a foreign key to the parent nest and join with the child by its primary key, like photos of content with posts when `posts.id` references `content.id`

## 0.4.2

### Fixed

- Every query shares one `Schema` per database, where each made its own, so the foreign keys and tables it looks up are read once while the app runs, not on every query. A page that made 99 queries makes 30. `LowData::Schema.reset` forgets them, as after a migration

## 0.4.1

### Added

- `LowData::Queries` for a module of queries that repositories share, so its tables are found as they are in a repository
- An included module's queries are class methods of the repository, as its own methods are

## 0.4.0

### Added

- Mirror Method Factory Pattern: Define an instance method then call it on the class, which creates an instance then calls the instance method

## 0.3.0

### Changed

- A bare table like `Posts` selects every column, and empty brackets like `Posts[]` select none
- Rows without a value sort last in both directions, on every database

### Fixed

- Assigning a hash to one column, `Posts(id: 1)[:title] = { ... }`, raises instead of storing `0`
- MySQL: upserts match on any unique key the row can't clash with, rather than only a table's sole unique key
- MySQL: a write returning a missing column raises before writing, and `<=>` raises a clear error, as MySQL has no `FULL JOIN`
- Postgres: a misspelt table, `Psots(...)`, raises `NoMethodError` rather than `NameError`

## 0.2.0

### Added

- Support nested joins, `Users[:username] + (Posts[:title] & Comments[:body])`
- Support tables nested under flat joins
- Column renaming: `Posts[:id, headline: :title]`
- Insert: `Posts << row`
- Upsert: `Posts(slug: 'hello') <= row`
- Update: `Posts(id: 1)[:title] = 'New'`
- Delete: `Posts(id: 1).delete`

### Changed

- Each table in a `+` chain nests in the table before it, rather than wherever its foreign key leads
- Operators return a new expression, so a named expression can be reused
