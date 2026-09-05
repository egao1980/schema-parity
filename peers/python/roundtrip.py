"""Accept / re-emit schema documents from stdin JSON. One request → one response."""

from __future__ import annotations

import json
import sys
import traceback
from typing import Any

Json = dict[str, Any] | list[Any] | str | int | float | bool | None


def _arrow_type(spec: Json) -> Any:
    import pyarrow as pa

    if isinstance(spec, str):
        mapping = {
            "utf8": pa.utf8(),
            "bool": pa.bool_(),
            "null": pa.null(),
            "int8": pa.int8(),
            "int16": pa.int16(),
            "int32": pa.int32(),
            "int64": pa.int64(),
            "uint8": pa.uint8(),
            "uint16": pa.uint16(),
            "uint32": pa.uint32(),
            "uint64": pa.uint64(),
            "float32": pa.float32(),
            "float64": pa.float64(),
            "binary": pa.binary(),
        }
        try:
            return mapping[spec]
        except KeyError as exc:
            raise ValueError(f"unsupported arrow type {spec!r}") from exc
    if not isinstance(spec, dict):
        raise TypeError(f"arrow type must be str or object, got {type(spec)}")
    kind = spec.get("kind")
    if kind == "list":
        return pa.list_(_arrow_type(spec["item"]))
    if kind == "struct":
        return pa.struct([_arrow_field(f) for f in spec["fields"]])
    raise ValueError(f"unsupported arrow type kind {kind!r}")


def _arrow_field(field: dict[str, Any]) -> Any:
    import pyarrow as pa

    return pa.field(field["name"], _arrow_type(field["type"]), nullable=bool(field.get("nullable", True)))


def handle_json(schema: Json, instance: Json | None) -> Json:
    from jsonschema import Draft7Validator

    if not isinstance(schema, dict):
        raise TypeError("json schema must be an object")
    Draft7Validator.check_schema(schema)
    if instance is not None:
        Draft7Validator(schema).validate(instance)
    return schema


def handle_xsd(schema: Json, instance: Json | None) -> Json:
    import xmlschema

    if not isinstance(schema, str):
        raise TypeError("xsd schema must be an XML string")
    xs = xmlschema.XMLSchema(schema)
    if instance is not None:
        xs.validate(instance)
    return schema


def handle_avro(schema: Json, instance: Json | None) -> Json:
    from fastavro.schema import parse_schema, to_parsing_canonical_form
    from fastavro.validation import validate

    parsed = parse_schema(schema)
    if instance is not None:
        validate(instance, parsed, raise_errors=True)
    return json.loads(to_parsing_canonical_form(parsed))


def handle_arrow(schema: Json, instance: Json | None) -> Json:
    import pyarrow as pa

    if instance is not None:
        raise ValueError("arrow instance validation is not supported")
    if not isinstance(schema, list):
        raise TypeError("arrow schema must be an array of fields")
    built = pa.schema([_arrow_field(f) for f in schema])
    return [
        {
            "name": field.name,
            "type": str(field.type),
            "nullable": field.nullable,
        }
        for field in built
    ]


HANDLERS = {
    "json": handle_json,
    "xsd": handle_xsd,
    "avro": handle_avro,
    "arrow": handle_arrow,
}


def handle(request: dict[str, Any]) -> dict[str, Any]:
    fmt = request.get("format")
    if fmt not in HANDLERS:
        raise ValueError(f"unknown format {fmt!r}")
    schema = HANDLERS[fmt](request.get("schema"), request.get("instance"))
    return {"ok": True, "schema": schema, "validated": "instance" in request, "error": None}


def main() -> int:
    try:
        request = json.load(sys.stdin)
        if not isinstance(request, dict):
            raise TypeError("request must be a JSON object")
        json.dump(handle(request), sys.stdout, allow_nan=False)
        sys.stdout.write("\n")
        return 0
    except Exception as exc:
        json.dump({"ok": False, "schema": None, "validated": False, "error": f"{type(exc).__name__}: {exc}"}, sys.stdout)
        sys.stdout.write("\n")
        traceback.print_exc(file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
