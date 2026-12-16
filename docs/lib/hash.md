# hash

`use hash`

Each function takes a string and hashes its bytes.

- `hash.sha256(s)` returns the 32 byte SHA-256 digest as a string of raw bytes.
- `hash.sha512(s)` returns the 64 byte SHA-512 digest as a string of raw bytes.
- `hash.blake2b(s, size)` returns the BLAKE2b digest of `s` as a string of `size` raw bytes. `size`
  is a whole number from 16 to 64 and may be left out, which gives 64.
- `hash.sha1(s)` returns the 20 byte SHA-1 digest as a string of raw bytes.
- `hash.md5(s)` returns the 16 byte MD5 digest as a string of raw bytes.
- `hash.crc32(s)` returns the CRC-32 of the bytes as a number from 0 to 4294967295. It is the
  checksum that zip and gzip use.
- `hash.hmac(key, s)` returns the 32 byte HMAC of `s` under `key` with SHA-256, as raw bytes.

SHA-1 and MD5 are broken for security. Use them only where a format asks for them.
`bytes.hex_encode` turns a digest into text.

The module binds the cryptex package for the digests and the HMAC, and the press package for
the CRC-32. Every function is pure, so a `static` or a `lazy` may call it.

## Digests

```assay
use hash
use bytes

print(bytes.hex_encode(hash.sha256("abc")))
print(bytes.hex_encode(hash.sha512("abc")).slice(0, 32))
print(bytes.hex_encode(hash.sha1("abc")))
print(bytes.hex_encode(hash.md5("abc")))
print(hash.crc32("123456789"))
print(bytes.hex_encode(hash.hmac("Jefe", "what do ya want for nothing?")))
assert(len(hash.sha256("")) == 32, "Expected a digest of 32 bytes")
```

```output
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
ddaf35a193617abacc417349ae204131
a9993e364706816aba3e25717850c26c9cd0d89d
900150983cd24fb0d6963f7d28e17f72
3421780262
5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843
```

- `print(bytes.hex_encode(hash.sha256("abc")))` makes line 1, the 64 hex digits of the SHA-256
  of `abc`.
- `print(bytes.hex_encode(hash.sha512("abc")).slice(0, 32))` makes line 2, the first 32 of the
  128 hex digits of the SHA-512, cut to fit a page. The SHA-1 line is 40 digits and the MD5 line
  is 32.
- `print(hash.crc32("123456789"))` makes line 5. It is a number, so no hex step is needed.
- `hash.hmac("Jefe", ...)` makes line 6, the HMAC from RFC 4231 test case 2.
- The `assert` prints nothing. `len(hash.sha256(""))` is 32 because a digest has that size for
  any input, including the empty string.

## BLAKE2b sizes

```assay
use hash
use bytes

print(len(hash.blake2b("abc")))
print(bytes.hex_encode(hash.blake2b("abc", 16)))
print(len(hash.blake2b("abc", 32)))
```

```output
64
cf4ab791c62b8d2b2109c90275287816
32
```

- `print(len(hash.blake2b("abc")))` makes line 1. With no size the digest has 64 bytes.
- `hash.blake2b("abc", 16)` asks for 16 bytes, so the hex text on line 2 has 32 digits.
- `print(len(hash.blake2b("abc", 32)))` makes line 3, `32`.

A size below 16 or above 64 stops the program with an error.
