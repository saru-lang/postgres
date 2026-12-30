# postgres

A driver for [PostgreSQL](https://www.postgresql.org) in [Saru](https://github.com/saru-lang/saru), for programs that use a database through `std::sql`. It speaks the protocol of the server itself, without libpq or any other C.

The prover shows these for every input:

- A command reaches the server with exactly the text that the program gave, whatever its arguments hold, and never twice.
- Whatever bytes a server sends, reading a message from them ends and stays in range.
- A message that is written is read back as the same.
- A connection that failed, or that has a transaction open, serves nobody else.

The proofs do not cover PostgreSQL. What the server makes of a message is [tested](tests/server.sa) with a real one, and what the driver makes of a server that breaks off or lies with [a false one](tests/pretended.sa).

## Install

It needs Saru 0.8.6 or later.

```sh
saru add -C shop github.com/saru-lang/postgres
```

## Use

`shop/main.sa`:

```python
use postgres
use std::os
use std::sql
use std::sql::driver

fn main(args: List[bytes]) -> int:
    if len(args) != 1:
        return 2
    db = sql.Pool[postgres.Conn].new(args[0])
    command = "select datname from pg_database where datname <> $1"
    match db.rows(command, 100, [driver.Text("it's")]):
        case Ok(rows):
            for row in rows:
                for value in row:
                    match value:
                        case driver.Text(name):
                            _ = os.stdout().write(f"{name}\n")
                        case _:
                            pass
            return 0
        case Err(driver.Rejected(code, text)):
            _ = os.stdout().write(f"{code}: {text}\n")
        case Err(driver.Lost(_, Some(said))):
            _ = os.stdout().write(f"the server has ended the connection: {said.text}\n")
        case Err(driver.Lost(_, None)):
            _ = os.stdout().write("the connection is lost\n")
        case Err(driver.PoolExhausted):
            _ = os.stdout().write("no connection is free\n")
    return 1
```

```sh
saru run shop 'postgres://ann:secret@db.example.com/shop'
```

Programs to begin from:

| | |
| --- | --- |
| [`examples/query`](examples/query/main.sa) | Runs a command with arguments and prints the rows, or what went wrong |
| [`examples/pool`](examples/pool/main.sa) | Stores many files at once over four connections, with values of several types |
| [`examples/script`](examples/script/main.sa) | Runs the commands on its standard input, one on each line, alone or `--together` in one transaction, with a `--limit` for each answer |
| [`examples/transaction`](examples/transaction/main.sa) | Moves money from one account to another, whole or not at all, and tries again when another transaction is in its way. It needs a table `accounts (name text primary key, money bigint)` |

```sh
saru run examples/query 'postgres://ann:secret@db.example.com/shop' 'select $1, now()' "it's"
```

## The address

`postgres://USER:PASSWORD@HOST:PORT/DATABASE?SETTING=VALUE`. The port is 5432 if it is left out, and the database has the name of the user.

| Setting | Meaning |
| --- | --- |
| `sslmode` | `require`, the default, and `verify-full` both use TLS and check the certificate and the name of the server, so `require` is stricter here than in libpq. `disable` uses no TLS. |
| `sslrootcert` | A file with the certificates to trust, instead of those of the system |
| `application_name` | The name that the server shows for the program |

Any other setting is refused. The driver signs in with SCRAM-SHA-256. It sends the password itself only over TLS, to a server that asks for it.

## Values

| `driver.Value` | Types that come as it |
| --- | --- |
| `Null` | any, when there is no value |
| `Bool` | `boolean` |
| `Integer` | `smallint`, `integer`, `bigint`, `oid` |
| `Real` | `real`, `double precision` |
| `Blob` | `bytea` |
| `Time` | `timestamp`, taken as UTC, and `timestamptz` |
| `Text` | all others, such as `numeric` and `date`, and times that a `Time` cannot say, such as `infinity` |

The server keeps microseconds, and a `Time` that goes there loses what it has beyond them. So a time finds its row, whether the program wrote it or read it. The server takes the type of an argument from the command. Where that leaves it open, write it there, as in `$1::int`.

## Limits

- `COPY`, `LISTEN` and cancelling a command are not supported. When an answer takes longer than `answerTimeout` of `sql.Limits`, the connection is given up, and the server may go on with the command.
- It does not sign in with MD5, GSSAPI, SSPI or client certificates, does not bind SCRAM to the TLS connection, and sends a password as it is, without SASLprep.
- It connects over TCP, not through Unix sockets.
- Each command is parsed by the server anew.
- What `SET` changes stays with a connection when it goes back to the pool. `SET LOCAL` in a transaction does not.

## Development

`tests/run.sh` starts a server in a temporary directory and runs the tests with it. It needs `saru`, `openssl` and the programs of PostgreSQL.

```sh
git config core.hooksPath .githooks
saru check .
tests/run.sh
```

## License

[Apache 2.0](LICENSE)
