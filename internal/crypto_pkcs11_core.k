namespace crypto_pkcs11_core;

import std;

inline fn ct_eq(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len {
        return false;
    }
    var diff: u8 = 0;
    for i in a.len {
        diff |= a[i] ^ b[i];
    }
    return diff == 0;
}
