# śūnyatā7

pure mumps hl7 v2 playground.
openness, interbeing, and interdependence in pipe-delimited ascii and utf-8.

## why

hl7 v2 and mumps share a strange philosophy.

1. interdependent boundaries.
the first bytes of MSH declare the delimiters for the rest of the message.
change MSH-1 or MSH-2 and every boundary shifts together.
utf-8 delimiters like ☸ work fine when MSH-18 says UNICODE UTF-8.

2. threefold openness.
in hl7 v2, a field has three states.
arisen holds form, like `|CLOUD|`.
open holds space, like `||`, leaving prior state untouched.
released sends `|""|`, letting go of prior state via `KILL`.

3. fourfold relation.
mumps `$DATA` returns four codes.
0 is unarisen.
1 is a standalone leaf.
10 is interbeing. no standalone value, held together by its descendants.
11 is woven. own value and descendants together.

4. non-dual adt.
real hl7 trigger events already read like a monastery log.
A01 admits a being.
A08 shifts form.
A11 cancels birth.
A17 swaps two beds.
A21 enters bardo while holding the mat.
A22 returns from bardo.
A24 links two beings.
A37 unlinks them.
A40 merges two mrns into one with mumps `MERGE`.
A03 steps out of the census.

## requirements

requires mumps and utf-8.
śūnyatā7 is built and tested with [yottadb](https://yottadb.org), and other m implementations should work.
the launcher sources `/usr/local/etc/ydb_env_set` and sets `ydb_chset=UTF-8`.

## quick start

run the pure-mumps test suite:

```bash
./bin/sunyata7 test
```

parse an hl7 message and inspect openness states:

```bash
./bin/sunyata7 parse < fixtures/impermanence.hl7
```

re-emit any hl7 message with a new component delimiter:

```bash
./bin/sunyata7 redelimit ☸ < fixtures/admit.hl7
```

walk through a non-dual adt sequence:

```bash
./bin/sunyata7 reset
./bin/sunyata7 adt < fixtures/admit.hl7
./bin/sunyata7 adt < fixtures/impermanence.hl7
./bin/sunyata7 adt < fixtures/admit2.hl7
./bin/sunyata7 adt < fixtures/swap.hl7
./bin/sunyata7 adt < fixtures/bardo_dharma.hl7
./bin/sunyata7 census
./bin/sunyata7 adt < fixtures/merge.hl7
./bin/sunyata7 census
```

collapse everyone in `^SUN7` into mrn 0:

```bash
./bin/sunyata7 merge-all
./bin/sunyata7 census
```

try the dada filters:

```bash
./bin/sunyata7 koan drop < fixtures/admit.hl7
./bin/sunyata7 koan drift 2 < fixtures/admit.hl7
./bin/sunyata7 koan dissolve < fixtures/admit.hl7
./bin/sunyata7 koan zcorpse < fixtures/admit.hl7
./bin/sunyata7 koan nest < fixtures/admit.hl7 | ./bin/sunyata7 koan unnest
./bin/sunyata7 koan math "1+2*3"
./bin/sunyata7 koan self
./bin/sunyata7 koan verify-self
```

`koan self` uses `$TEXT` to emit `SUN7KOAN.m` itself as an `ORU^R01` observation.
observer equals observed.

walk `^SUN7` as a `$DATA` tree:

```bash
./bin/sunyata7 tetra
```

send a deprecated v2.3 `QRD` query:

```bash
./bin/sunyata7 adt < fixtures/query_deprecated.hl7
```

run native mllp over tcp (default port 2575):

```bash
./bin/sunyata7 serve 2575
./bin/sunyata7 send 127.0.0.1 2575 < fixtures/admit.hl7
```

watch two mumps `JOB` processes debate over mllp:

```bash
./bin/sunyata7 monks 6
```

snapshot the live yottadb process via `ZSHOW` or measure utf-8 chars, bytes, and columns:

```bash
./bin/sunyata7 meta
./bin/sunyata7 meta measure "無我"
```

fire `$ZTRIGGER` automatic karma on raw `^SUN7` writes and releases:

```bash
./bin/sunyata7 trig demo
```

run the eightfold-path fuzzer (888 deterministic messages) or full local ci:

```bash
./bin/sunyata7 fuzz 888
./bin/ci
```
