# machin-protobuf

A **protobuf wire-format inspector** (like `protoc --decode_raw`) written in **[machin](https://github.com/javimosch/machin)** (MFL). Give it a hex-encoded [Protocol Buffers](https://protobuf.dev) message and it prints the field tree — field numbers, values, and nested sub-messages — with no `.proto` schema. Single native binary, links only libc.

Part of [**awesome-machin**](https://github.com/javimosch/awesome-machin) — the machin ecosystem.

## Why it exists (dogfooding)

The protobuf wire format is the encoding under gRPC, most binary APIs, and the WhatsApp protocol. This tool implements the codec **entirely in MFL** on top of machin's `bytes` type (v0.40.0+) — varints, tags, length-delimited fields, fixed32/64 — proving the binary surface (`from_hex`/`byte_at`/`bytes_sub`/`len`) is enough to build a real wire protocol with **no new builtins**. Since machin v0.40.0 introduced native bitwise operators and non-decimal integer literals, the shifts and masks now use real bit ops (`&` `|` `^` `<<` `>>`) and hex literals.

It's also the codec layer for a future native WhatsApp client.

## Build

Needs the [machin](https://github.com/javimosch/machin) compiler (v0.40.0+) on `PATH` and a C compiler.

```bash
./build.sh                          # → ./machin-protobuf
MACHIN=~/ai/machin/machin ./build.sh
```

## Use

```bash
machin-protobuf 089601              # 1: 150
machin-protobuf 1a03089601          # 3: { 1: 150 }
machin-protobuf 120774657374696e67  # 2: "testing"
echo '08 96 01 12 02 68 69' | machin-protobuf -   # spaces ok; reads stdin
```

```
$ machin-protobuf 0896011a0308960112026869
1: 150
3: {
  1: 150
}
2: "hi"
```

Each line is `field: value`:

- **varint** (wire type 0) → a decimal integer
- **length-delimited** (wire type 2) → a quoted `"string"` if printable, a nested `{ … }` message if it parses, else hex
- **fixed64 / fixed32** (wire types 1 / 5) → an integer tagged `(i64)` / `(i32)`

> Like every schemaless protobuf decoder, length-delimited fields are ambiguous: a short ASCII string can also parse as a message. machin-protobuf prefers the **string** reading when the bytes are printable (real nested messages almost always carry non-printable framing bytes), then falls back to nested message, then raw hex.

## Library

[`pb.src`](pb.src) is also a reusable MFL protobuf library — vendor it and call the encoders/decoders directly:

```machin
msg := bytes_concat(pb_field_varint(1, 150), pb_field_bytes(2, bytes("hi")))
// to_hex(msg) -> "0896011202 6869"
pb_dump(msg, "")                 // print the tree
v, next := pb_varint(b, off)     // low-level readers
```

## Layout

```
machin-protobuf/
├── pb.src        # the inspector + protobuf wire codec library (MFL)
├── build.sh      # encode → compile to native
└── README.md
```
