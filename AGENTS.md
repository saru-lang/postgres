# postgres

A driver for PostgreSQL in Saru, which programs use through `sql.Pool` of `std.database.sql`. Saru looks like Python and means something else, so read [its skill](https://github.com/saru-lang/saru/blob/v0.3.0/skills/saru/SKILL.md) before you write it.

## Which checks to run

```sh
saru check .
tests/run.sh
```

The first proves the driver, and the second tests it with a real server. `saru check` takes `internal/` only as part of the whole package.

## What is easily broken

- An answer has succeeded only when the server says that it is ready again. Whatever tells a program of a success goes through `follow` or `outcome` in `conn.sa`, which remember a refusal that came after the rows.
- `asksOnce` in `spec.sa` and `commandStays` in `internal/wire/spec.sa` together say that an argument cannot change a command. Neither is enough alone.
- After the server agrees to TLS, `secured` reads one byte and no more, because what else came before the keys could be from anybody.

## Handbook

Types: none
Stage: development
Facts: a tag such as v0.1.0 is a version, which `saru add` takes
Preview: none, because a package runs only within other programs
Exceptions: none
