# the hash module against published test vectors
use hash
use bytes

fn want(digest: str, hex: str) -> bool { bytes.hex_encode(digest) == hex }
let long56 = "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"
let digits = "1234567890".repeat(8)

assert(
    want(hash.sha256(""), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"),
    "Expected the sha256 of nothing"
)
assert(
    want(hash.sha256("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"),
    "Expected the sha256 of abc"
)
assert(
    want(hash.sha256(long56), "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1"),
    "Expected the sha256 of two blocks"
)
let million = "a".repeat(1000000)
assert(
    want(hash.sha256(million), "cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0"),
    "Expected the sha256 of a million a"
)
assert(
    len(hash.sha256("x")) == 32 and len(hash.sha1("x")) == 20 and len(hash.md5("x")) == 16,
    "Expected sizes"
)

assert(
    want(
        hash.sha512("abc"),
        "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a"
            + "2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f"
    ),
    "Expected the sha512 of abc"
)
assert(
    want(
        hash.blake2b("abc"),
        "ba80a53f981c4d0d6a2797b69f12f6e94c212f14685ac4b74b12bb6fdbffa2d1"
            + "7d87c5392aab792dc252d5de4533cc9518d38aa8dbf1925ab92386edd4009923"
    ),
    "Expected the blake2b of abc"
)
assert(
    want(
        hash.blake2b("abc", 32),
        "bddd813c634239723171ef3fee98579b94964e3bb1cb3e427262c8c068d52319"
    ),
    "Expected the blake2b of abc at 32 bytes"
)

assert(
    want(hash.sha1(""), "da39a3ee5e6b4b0d3255bfef95601890afd80709"),
    "Expected the sha1 of nothing"
)
assert(
    want(hash.sha1("abc"), "a9993e364706816aba3e25717850c26c9cd0d89d"),
    "Expected sha1 of abc"
)
assert(
    want(hash.sha1(long56), "84983e441c3bd26ebaae4aa1f95129e5e54670f1"),
    "Expected sha1 of 56"
)

assert(
    want(hash.md5(""), "d41d8cd98f00b204e9800998ecf8427e"),
    "Expected the md5 of nothing"
)
assert(
    want(hash.md5("a"), "0cc175b9c0f1b6a831c399e269772661"),
    "Expected the md5 of a"
)
assert(
    want(hash.md5("abc"), "900150983cd24fb0d6963f7d28e17f72"),
    "Expected the md5 of abc"
)
assert(
    want(hash.md5("message digest"), "f96b697d7cb7938d525a2f31aaf161d0"),
    "Expected the md5 of message digest"
)
assert(
    want(hash.md5("abcdefghijklmnopqrstuvwxyz"), "c3fcd3d76192e4007dfb496cca67e13b"),
    "Expected the md5 of the letters"
)
assert(
    want(hash.md5(digits), "57edf4a22be3c955ac49da2e2107b67a"),
    "Expected md5 of digits"
)

assert(hash.crc32("") == 0 and hash.crc32("a") == 3904355907, "Expected the crc32 of short text")
assert(hash.crc32("123456789") == 3421780262, "Expected the crc32 check value")
assert(
    hash.crc32("The quick brown fox jumps over the lazy dog") == 1095738169,
    "Expected a crc32"
)

let key_b = "\x0b".repeat(20), greeting = "Hi There"
let question = "what do ya want for nothing?"
let block_text = "Test Using Larger Than Block-Size Key - Hash Key First"
let big_key = "\xaa".repeat(131)
assert(
    want(
        hash.hmac(key_b, greeting),
        "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7"
    ),
    "Expected RFC 4231 case 1"
)
assert(
    want(
        hash.hmac("Jefe", question),
        "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843"
    ),
    "Expected RFC 4231 case 2"
)
assert(
    want(
        hash.hmac(big_key, block_text),
        "60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54"
    ),
    "Expected RFC 4231 case 6, a key of more than one block"
)
assert(
    want(hash.hmac("", ""), "b613679a0814d9ec772f95d778c35fc5ff1697c493715653c6c712144292c5ad"),
    "Expected an empty key and text"
)
assert(hash.sha256("a\x00b") != hash.sha256("a"), "Expected a zero byte to count")
