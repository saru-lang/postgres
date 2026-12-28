# postgres

A driver for PostgreSQL in Saru, which programs use through `sql.Pool` of `std::sql`. Saru looks like Python and means something else, so read `saru doc guide` before you write it.

## Which checks to run

```sh
saru check .
tests/run.sh
```

The first proves the driver. The second starts a server and runs `saru test --strict .` with it, which starts the programs in `examples/`. Without a server, `saru test .` runs only the tests with a false one. `saru check` takes `internal/` only as part of the whole package.

A test looks at what an example does, and an example is written for people who use the driver. What a promise says needs none.

## What is easily broken

- An answer has succeeded only when the server says that it is ready again. Whatever tells a program of a success goes through `follow` or `outcome` in `conn.sa`, which remember a refusal that came after the rows.
- `asksOnce` in `spec.sa` and `commandStays` in `internal/wire/spec.sa` together say that an argument cannot change a command. Neither is enough alone.
- `askForTls` in `signin.sa` promises to read one byte of the server's answer and no more, because what else came before the keys could be from anybody.
- The tests run at the same time in one database, so no two use the same table.
- Two transactions at once can fail with 40001 or with 40P01, and both are to be tried again, as `examples/transaction` does.

## Handbook

Types: none
Stage: development
Facts: a tag such as v0.1.0 is a version, which `saru add` takes
Preview: none, because a package runs only within other programs
Exceptions: project/spec-folder, because spec.sa says what `spec/features` would, and the names of the tests say the rest
