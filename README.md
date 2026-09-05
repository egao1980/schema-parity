# schema-parity

Interop canary: [`schema-protocol`](https://github.com/egao1980/schema-protocol) format backends vs gold **Python** / **JS** schema implementations.

Lisp owns the harness and the `defschema` corpus. Foreign peers accept (and optionally re-emit) the emitted documents. **CI-only — not published to GHCR.**

```
defschema
  → emit-schema :format :json  → jsonschema / Ajv          → parse-schema
    → emit-schema :format :xsd   → xmlschema                 → parse-schema
    → emit-schema :format :avro  → fastavro / avsc           → parse-schema
    → emit-schema :format :arrow → pyarrow / apache-arrow    → parse-schema
         field JSON / IPC / Parquet (field-5 ARROW:schema)
```

A pass is: foreign impl accepts the document; when the format can parse, Lisp `parse-schema` of the peer re-emit still `parse`s the catalog instance. Arrow instance checks stay on the Lisp compiled class (column layout only).

## Run

```bash
cd peers/node && npm install
cd ../python && uv sync
export SCHEMA_PARITY_PEERS=1
CL_SOURCE_REGISTRY="/path/to/cl-workspace//:" ros -l scripts/run.lisp
```

Lisp↔Lisp only (no Node/Python):

```bash
export SCHEMA_PARITY_PEERS=0
ros -l scripts/run.lisp
```

## Matrix

See [MATRIX.md](MATRIX.md).

## Env

| Variable | Default | Meaning |
|----------|---------|---------|
| `SCHEMA_PARITY_PEERS` | on | `0` skips Node/Python peers |

## License

MIT
