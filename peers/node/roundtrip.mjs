#!/usr/bin/env node
/** Accept / re-emit schema documents from stdin JSON. One request → one response. */

import { readFileSync } from "node:fs";
import Ajv from "ajv";
import avro from "avsc";
import { Bool, Field, Float64, Int8, Int16, Int32, Int64, List, Null, Schema, Struct, Utf8 } from "apache-arrow";

const ajv = new Ajv({ strict: false, allErrors: true });

function arrowType(spec) {
  if (typeof spec === "string") {
    switch (spec) {
      case "utf8":
        return new Utf8();
      case "bool":
        return new Bool();
      case "null":
        return new Null();
      case "int8":
        return new Int8();
      case "int16":
        return new Int16();
      case "int32":
        return new Int32();
      case "int64":
        return new Int64();
      case "float64":
        return new Float64();
      default:
        throw new Error(`unsupported arrow type ${spec}`);
    }
  }
  if (spec?.kind === "list") {
    return new List(new Field("item", arrowType(spec.item), true));
  }
  if (spec?.kind === "struct") {
    return new Struct((spec.fields ?? []).map(arrowField));
  }
  throw new Error(`unsupported arrow type ${JSON.stringify(spec)}`);
}

function arrowField(field) {
  return new Field(field.name, arrowType(field.type), Boolean(field.nullable ?? true));
}

function handleJson(schema, instance) {
  if (schema === null || typeof schema !== "object" || Array.isArray(schema)) {
    throw new TypeError("json schema must be an object");
  }
  const validate = ajv.compile(schema);
  if (instance !== undefined) {
    if (!validate(instance)) {
      throw new Error(ajv.errorsText(validate.errors));
    }
  }
  return schema;
}

function handleAvro(schema, instance) {
  const type = avro.Type.forSchema(schema, { wrapUnions: true });
  if (instance !== undefined) {
    type.isValid(instance, { errorHook: (path, value) => {
      throw new Error(`avro invalid at ${path.join(".")}: ${JSON.stringify(value)}`);
    }});
  }
  const spec = type.schema({ exportAttrs: false });
  return typeof spec === "string" ? JSON.parse(spec) : spec;
}

function handleArrow(schema, instance) {
  if (instance !== undefined) {
    throw new Error("arrow instance validation is not supported");
  }
  if (!Array.isArray(schema)) {
    throw new TypeError("arrow schema must be an array of fields");
  }
  const built = new Schema(schema.map(arrowField));
  return built.fields.map((field) => ({
    name: field.name,
    type: String(field.type),
    nullable: field.nullable,
  }));
}

const HANDLERS = {
  json: handleJson,
  avro: handleAvro,
  arrow: handleArrow,
};

function handle(request) {
  const fmt = request.format;
  const handler = HANDLERS[fmt];
  if (!handler) {
    throw new Error(`unknown format ${fmt}`);
  }
  const schema = handler(request.schema, Object.hasOwn(request, "instance") ? request.instance : undefined);
  return { ok: true, schema, validated: Object.hasOwn(request, "instance"), error: null };
}

function main() {
  const raw = readFileSync(0, "utf8");
  try {
    const request = JSON.parse(raw);
    if (request === null || typeof request !== "object" || Array.isArray(request)) {
      throw new TypeError("request must be a JSON object");
    }
    process.stdout.write(`${JSON.stringify(handle(request))}\n`);
  } catch (err) {
    process.stdout.write(`${JSON.stringify({ ok: false, schema: null, validated: false, error: String(err) })}\n`);
    console.error(err);
    process.exitCode = 1;
  }
}

main();
