# schema-parity matrix

Status: `have` · `partial` · `missing` · `skip`

Corpus: `addr` / `person` / `note` / `palette` / tagged `shape`.

| Format | Lisp emit→parse | Python accept | Python reemit→Lisp | JS accept | JS reemit→Lisp | instance |
|--------|-----------------|---------------|--------------------|-----------|----------------|----------|
| `:json` | have | have (jsonschema Draft-07) | have | have (Ajv draft-07) | have | have |
| `:xsd` | have | have (xmlschema 1.0) | have | skip (no solid XSD JS) | skip | skip |
| `:avro` | have | have (fastavro) | have (canonical) | have (avsc) | have | have (non-union) |
| `:arrow` | skip (`parse-schema` not implemented) | have (pyarrow) | skip | have (apache-arrow) | skip | skip |

Tagged `shape` Avro: **accept only**. Emit is a union of records; `parse-schema` has no wrapper class, and Avro JSON instances need `{"circ":{…}}` wrapping.

## skipped

| Route | notes |
|-------|-------|
| XSD 1.1 (`xs:assert` / `xs:alternative`) | wave-2 — xmlschema 1.1 support is incomplete |
| Arrow `parse-schema` | `schema-protocol-arrow` signals `schema-error` |
| JS XSD | no maintained non-native validator |
| Tagged Avro `parse-schema` | union of records; compile looks up a wrapper name that was never defined |
| Protobuf `.proto` | not a `schema-protocol` format backend |
