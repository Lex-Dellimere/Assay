# hash

`def hash = import "hash";`

Each function takes a string and hashes its bytes.

- `hash.sha256(s)` returns the 32 byte SHA-256 digest as a string of raw bytes.
- `hash.sha1(s)` returns the 20 byte SHA-1 digest as a string of raw bytes.
- `hash.md5(s)` returns the 16 byte MD5 digest as a string of raw bytes.
- `hash.crc32(s)` returns the CRC-32 of the bytes as a number from 0 to 4294967295. It is the
  checksum that zip and gzip use.
- `hash.hmac(key, s)` returns the 32 byte HMAC of `s` under `key` with SHA-256, as raw bytes.

`bytes.hex` turns a digest into text.

## Example

```assay
let hash = import "hash", bytes = import "bytes"

print(bytes.hex(hash.sha256("abc")))
print(bytes.hex(hash.sha1("abc")))
print(bytes.hex(hash.md5("abc")))
print(hash.crc32("123456789"))
print(bytes.hex(hash.hmac("Jefe", "what do ya want for nothing?")))
assert(len(hash.sha256("")) == 32, "Expected a digest of 32 bytes")
```
