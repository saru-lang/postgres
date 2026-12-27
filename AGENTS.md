# postgres

A driver for PostgreSQL in Saru, which programs use through `sql.Pool` of `std::sql`. Saru looks like Python and means something else, so read `saru doc guide` before you write it.

## Which checks to run

```sh
saru check .
tests/run.sh
```

The first proves the driver, and the second tests it with a real server. `saru check` takes `internal/` only as part of the whole package.

## What is easily broken

- An answer has succeeded only when the server says that it is ready again. Whatever tells a program of a success goes through `follow` or `outcome` in `conn.sa`, which remember a refusal that came after the rows.
- `asksOnce` in `spec.sa` and `commandStays` in `internal/wire/spec.sa` together say that an argument cannot change a command. Neither is enough alone.
- `askForTls` in `signin.sa` promises to read one byte of the server's answer and no more, because what else came before the keys could be from anybody.
- `pool/goodbye` in `tests/live/main.sa` runs ahead of all cases that leave the server without a word, because it compares the server's count of such sessions.

## Handbook

Types: none
Stage: development
Facts: a tag such as v0.1.0 is a version, which `saru add` takes
Preview: none, because a package runs only within other programs
Exceptions: none
