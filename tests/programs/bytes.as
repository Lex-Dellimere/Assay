# the bytes module writes bytes as text and packs numbers into bytes
use bytes

assert(
    bytes.hex_encode("") == "" and bytes.hex_encode("\x00\xff\x10Az") == "00ff10417a",
    "Expected hex"
)
assert(bytes.hex_decode("00ff10417a") == "\x00\xff\x10Az", "Expected bytes from hex")
assert(
    bytes.hex_decode("00FF10417A") == "\x00\xff\x10Az" and bytes.hex_decode("") == "",
    "Expected upper case hex"
)

fn reason(f: fn, text: any) -> any { try f(text) catch e { e.message } }
fn kind(f: fn, text: any) -> any { try f(text) catch e { e.data } }
assert(kind(bytes.hex_decode, "0g") == "invalid hex digit", "Expected a hex kind")
assert(
    kind(bytes.hex_decode, "abc") == "hex input must contain pairs of digits",
    "Expected a pairs kind"
)
assert(
    reason(bytes.hex_decode, "0g") == "bytes.hex_decode: invalid hex digit",
    "Expected a hex message"
)
assert(
    reason(bytes.hex_decode, "abc") == "bytes.hex_decode: hex input must contain pairs of digits",
    "Expected a pairs message"
)

let vectors = ["": "", "f": "Zg==", "fo": "Zm8=", "foo": "Zm9v", "foob": "Zm9vYg=="]
for plain, coded in vectors {
    assert(bytes.base64_encode(plain) == coded, "Expected base64 " + coded)
    assert(bytes.base64_decode(coded) == plain, "Expected the text back from " + coded)
}
assert(
    bytes.base64_encode("fooba") == "Zm9vYmE=" and bytes.base64_encode("foobar") == "Zm9vYmFy",
    "Expected more"
)
assert(bytes.base64_decode("Zm9vYmE=") == "fooba", "Expected fooba")
assert(
    bytes.base64_encode("\xff\xfe\xfd") == "//79" and bytes.base64_decode("//79") == "\xff\xfe\xfd",
    "Expected + and /"
)
assert(
    kind(bytes.base64_decode, "Zg=") == "base64 length must be a multiple of four"
        and kind(bytes.base64_decode, "Zg") == "base64 length must be a multiple of four",
    "Expected padding"
)
assert(
    kind(bytes.base64_decode, "Z!==") == "invalid base64 character"
        and kind(bytes.base64_decode, "Zh==") == "non-canonical base64 trailing bits",
    "Expected bad text"
)
assert(
    kind(bytes.base64_decode, "Z=g=") == "invalid base64 padding",
    "Expected padding inside the text"
)

assert(
    bytes.pack("") == "" and len(bytes.pack("u8 u8", 1, 2)) == 2,
    "Expected an empty format and two bytes"
)
assert(bytes.hex_encode(bytes.pack("u8 i8", 255, -1)) == "ffff", "Expected bytes")
assert(bytes.hex_encode(bytes.pack("u16", 513)) == "0102", "Expected little endian")
assert(bytes.hex_encode(bytes.pack("u16be", 513)) == "0201", "Expected big endian")
assert(bytes.hex_encode(bytes.pack("i16 i16be", -2, -2)) == "fefffffe", "Expected 16 bit signs")
assert(
    bytes.hex_encode(bytes.pack("u32 u32be", 1, 1)) == "0100000000000001",
    "Expected 32 bit words"
)
assert(bytes.hex_encode(bytes.pack("i32", -1)) == "ffffffff", "Expected a signed word")
assert(bytes.hex_encode(bytes.pack("u64", 1)) == "0100000000000000", "Expected a 64 bit word")
assert(
    bytes.hex_encode(bytes.pack("i64be", -2)) == "fffffffffffffffe",
    "Expected a signed 64 bit word"
)
assert(
    bytes.hex_encode(bytes.pack("f32be f64", 1, 1)) == "3f800000000000000000f03f",
    "Expected floats"
)
assert(
    bytes.hex_encode(bytes.pack("f64be", -2)) == "c000000000000000",
    "Expected a big endian double"
)
assert(bytes.hex_encode(bytes.pack("  u8   u8  ", 1, 2)) == "0102", "Expected spaces to part words")
assert(
    bytes.hex_encode(bytes.pack("u8 u8 u8 u8", 0, 255, 128, 127)) == "00ff807f",
    "Expected the u8 range"
)
assert(bytes.hex_encode(bytes.pack("i8 i8", -128, 127)) == "807f", "Expected the i8 range")
assert(
    bytes.hex_encode(bytes.pack("u16 i16", 65535, -32768)) == "ffff0080",
    "Expected the 16 bit range"
)
assert(
    bytes.hex_encode(bytes.pack("u32 i32", 4294967295, -2147483648)) == "ffffffff00000080",
    "Expected 32 bits"
)
assert(
    bytes.hex_encode(bytes.pack("u64", 18446744073709549568)) == "00f8ffffffffffff",
    "Expected u64 limit"
)
assert(
    bytes.hex_encode(bytes.pack("i64", -9223372036854775808)) == "0000000000000080",
    "Expected i64 limit"
)

fn same(format: str, items: array) -> bool where len(items) == 3 {
    let back = bytes.unpack(format, bytes.pack(format, items[0], items[1], items[2]))
    return back.join(",") == items.join(",")
}
assert(same("u8 i16 u32", [200, -300, 3000000000]), "Expected a round trip")
assert(same("u16be i32be f64", [65535, -2147483648, 0.1]), "Expected a big endian round trip")
assert(same("i8 u64 i64", [-128, 9007199254740992, -9007199254740992]), "Expected 64 bit trips")
assert(same("f32 f32be f64be", [0.5, -1.25, 1e300]), "Expected float trips")
assert(bytes.unpack("u8 u8", "\x01\xff").join(",") == "1,255", "Expected two numbers")
assert(bytes.unpack("i8 i8", "\x01\xff").join(",") == "1,-1", "Expected signed bytes")
assert(
    bytes.unpack("u16 u16be", "\x01\x02\x01\x02").join(",") == "513,258",
    "Expected both orders"
)
assert(
    bytes.unpack("i16 i16be", "\xfe\xff\xff\xfe").join(",") == "-2,-2",
    "Expected 16 bit signs"
)
assert(bytes.unpack("u64be", "\x00\x00\x00\x00\x00\x00\x01\x00")[0] == 256, "Expected u64")
assert(
    bytes.unpack("u64", "\xff\xff\xff\xff\xff\xff\xff\xff")[0] == 18446744073709551616,
    "Expected max"
)
assert(bytes.unpack("f32", "\x00\x00\xc0\x3f")[0] == 1.5, "Expected a float")
assert(len(bytes.unpack("", "")) == 0, "Expected nothing")
assert(bytes.unpack("u8 u16", bytes.pack("u8 u16", 1, 2)).join(",") == "1,2", "Expected a pair")
let why = try bytes.unpack("u16", "abc") catch e { e.message }
assert(why == "bytes.unpack: the format takes 2 bytes and the string has 3", "Expected a length")
assert(
    try bytes.unpack("u32", "ab") catch e { e.data } == "syntax",
    "Expected a short string to fail"
)
assert(try bytes.unpack("", "a") catch e { e.data } == "syntax", "Expected a long string to fail")

let odd = bytes.unpack("f64", "\xff\xff\xff\xff\x00\x00\xfc\xff")[0]
assert(odd != odd, "Expected the bits of a nan to give a plain nan")
assert(str(odd) == "nan", "Expected a nan to print as nan")
let thin = bytes.unpack("f32", "\xff\xff\xff\xff")[0]
assert(thin != thin, "Expected the bits of a short nan to give a plain nan")
