# schema-parity matrix

Status: `have` · `partial` · `missing` · `skip`

Corpus: `addr` / `person` / `note` / `palette` / tagged `shape`.

| Format | Lisp emit→parse | Python accept | Python reemit→Lisp | JS accept | JS reemit→Lisp | instance |
|--------|-----------------|---------------|--------------------|-----------|----------------|----------|
| `:json` | have | have (jsonschema Draft-07) | have | have (Ajv draft-07) | have | have |
| `:xsd` | have | have (xmlschema 1.0) | have | skip (no solid XSD JS) | skip | skip |
| `:avro` | have | have (fastavro) | have (canonical) | have (avsc) | have | have (non-union) |
| `:arrow` | have (lossy) | have (pyarrow) | have (identity field JSON) | have (apache-arrow) | have (identity field JSON) | have (Lisp parse) |

Arrow `parse-schema` accepts: native `arrow-schema`, peer field JSON, IPC stream/file octets, Parquet octets (field-5 `ARROW:schema`, else the SchemaElement tree). Lossy: column layout only — no constraints, enums, or tagged-union identity. Tagged `shape` stays flattened (`:extra :allow`).

Tagged `shape` Avro: Lisp emit is a union of records → tagged wrapper (`:tag` inferred from a shared field; `eql` recovered from field `default`). Lisp instance stays flat `{"kind":"circ","r":1.5}`. Foreign peers accept the union schema; Avro JSON instances are not sent (avsc wants `{"circ":{…}}`; fastavro canonical form drops `default`, so Lisp cannot recover variant tags from the peer document).

## skipped

| Route | notes |
|-------|-------|
| XSD 1.1 (`xs:assert` / `xs:alternative`) | wave-2 — xmlschema 1.1 support is incomplete |
| JS XSD | no maintained non-native validator |
| Arrow constraints / enums / tags | not in the physical schema |
| Tagged Avro peer instance | Avro JSON union wrapping; canonical re-emit strips defaults |
| Protobuf `.proto` | not a `schema-protocol` format backend |
