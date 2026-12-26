# postgres

A driver for PostgreSQL for programs in Saru, whose authors want to use a database through `std.database.sql` and to rely on proofs for what goes over the wire. It signs in, runs commands with values beside them, gives rows and has transactions. It uses nothing but the standard library of Saru.

It does not write SQL, map rows to types or move a schema from one version to the next. What PostgreSQL has beyond `std.database.sql`, such as `COPY`, `LISTEN` and cancelling a command, is left out.
