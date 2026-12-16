# Patches to registry packages

Each directory here is a copy of a registry package at the version in mbuild.lock before the
copy, and mbuild.mettle points the build at it with `mb_replace_path`. Every change below
removes a warning that the compiler prints for the package. Line numbers refer to the upstream
files. None of the changes alters the result for any input the package handled before.

## args v0.1.1

error.mettle, lines 133, 140, 141, 150, 152, 154, 161, 166 and 180, in `args_write_error`.

- The compiler prints `This call to quote_opt can pass a null pointer that it dereferences` and
  `This reads through a pointer that a path to this line leaves null`.
- This happens because the local `o` is null when `err_opt` is negative, and cases 11, 13 and 14
  pass it to `quote_opt` without a test.
- `o` starts as `a->opts`, a bool `has` records whether `err_opt` is set, and every use of `o`
  tests `has`.

## cryptex v0.3.0

ecc/curve25519.mettle, lines 1039 and 1041, in `crx_c25_check_equation`.

- The compiler prints `reaches index -42949672960 of lut_a` and `reaches index -32212254720 of
  g_crx_c25_bwin`.
- This happens because the table index comes from a sliding window digit that the compiler cannot
  bound, although the windows only yield odd digits from -3 to 3 and from -15 to 15.
- The verifier returns -1 when a digit is outside those ranges, a case that never occurs.

rsa/rsa.mettle, line 742, in `cr_rsa_sign_pkcs1`.

- The compiler prints `This call to crx_rsa_pkcs1_pad can pass a null pointer that it
  dereferences`.
- This happens because `crx_rsa_oid` returns null for an unknown hash and the result goes straight
  into the padding call.
- The function stores the pointer, wipes the digest and returns `CR_E_ARG` when it is null.

recipes/totp.mettle, line 293, in `cr_totp_secret_from_text`.

- The compiler prints `This reads through a pointer that a path to this line leaves null`.
- This happens because an empty text may carry a null `chars` pointer, and the counting loops read
  through it.
- The function returns `CR_OK` with `*out_len` already 0 when `chars` is null, which is the result
  the empty text gave before.

## mtls v0.2.2

crypto/hash.mettle, line 212, in `mtls_prf12`.

- The compiler prints `reaches 9223372036854775808 bytes at offset 0 of t, which holds 64 bytes`.
- This happens because an unknown hash gives a length of 0, so the loop never advances, and a
  length above 64 would overrun the 64 byte buffers.
- The function zeroes the output and returns when the hash length is outside 1 to 64.

tls/conn.mettle line 596 (`mtls13_finished`), tls/client.mettle line 190, tls/server.mettle
line 141 and tls/ks13.mettle lines 40 and 56 (`mtls13_handshake`, `mtls13_master`).

- The compiler prints `This call to mtls_hmac goes out of bounds: it reaches 64 bytes at offset 0
  of fk, which holds 48 bytes`, and the same for `mtls_hkdf_extract` and the buffer `d`.
- This happens because these buffers hold 48 bytes while the hash length can be 64, and the HMAC
  key schedule reads that many bytes. This is a latent overread for SHA 512. No TLS 1.3 suite uses
  it today.
- The buffers `fk`, `d` and `z` hold 64 bytes, and the wipes after them cover 64.

tls/stream.mettle, line 106, in `mtls_stream_client`.

- The compiler prints `This call to mtls_client_start reads memory from mtls_client_new at line
  104 before anything tests the pointer for null`.
- This happens because the code tests the stream and never the connection, and `mtls_client_new`
  returns null when memory runs out.
- The connection pointer lives in a local that the function tests before it starts the handshake,
  and it returns `MTLS_E_NOMEM` when it is null.

## press v0.1.0

deflate/wrap.mettle, lines 104, 106 and 120, in `press_gzip_decompress`.

- The compiler prints `This reads through a pointer that a path to this line leaves null`, and
  `This call to press_rd32 can pass a null pointer`.
- This happens because a null `src` with `n` equal to 0 reaches the member loop.
- The function returns `PRESS_E_TRUNC` when `src` is null, which is what the header check returned
  for an input shorter than 10 bytes.

zstd/dec.mettle, lines 537 and 540, in `pzs_decompress`.

- The compiler prints `This call to press_rd32 can pass a null pointer that it dereferences`.
- This happens because a null `p` with `n` equal to 0 reaches the frame loop.
- The function returns `PRESS_OK` when `p` is null, which is what the empty loop returned.

zstd/fse.mettle, line 326, in `pzs_log2_256`.

- The compiler prints `This writes memory from malloc at line 325 before testing the pointer for
  null`.
- This happens because the table allocation is used without a test.
- The table is built in `log2_table`, which returns null on failure, and `pzs_log2_256` then
  computes the same value with `log2_exact` for each lookup.

## regex v0.1.1

dfa/lazy.mettle, line 178, in `grow_table`.

- The compiler prints `This writes memory from malloc at line 177 before testing the pointer for
  null`.
- This happens because the new table is filled without a test.
- `grow_table` returns when the allocation fails, and `intern` returns `GIVEUP` when the old table
  has no free slot, which the engine already handles as a search it cannot finish.

syntax/parse.mettle, lines 196 and 688, in `loose` and the group name copy.

- The compiler prints `This writes memory from malloc at line 190 before testing the pointer for
  null`, and the same at line 686.
- This happens because both buffers are written without a test.
- `loose` returns an empty string, which no property name matches, and the group name copy fails
  the parse with `REGEX_E_SIZE`.

