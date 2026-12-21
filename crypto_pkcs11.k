namespace crypto_pkcs11;

import std;
import .internal.crypto_pkcs11_core;

struct KeyObject {
    handle:     i64      = 0,
    label:      u8[..31] = "",
    is_private: bool     = true,
}

struct HsmToken {
    pin:          u8[..15]     = "1234",
    session_open: bool         = false,
    logged_in:    bool         = false,
    objects:      KeyObject[8] = [KeyObject { .. }; 8],
    count:        i64          = 0,
}

inline fn pkcs11_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "session_closed"; }
    if rc == 2 { return "login_required"; }
    if rc == 3 { return "invalid_pin"; }
    return "object_not_found";
}

inline fn register_object(tok: HsmToken&, handle: i64, label: const u8[:], is_private: bool) -> bool {
    if tok.count >= 8 || label.len > 31 || handle <= 0 {
        return false;
    }
    tok.objects[(tok.count) & 7] = KeyObject { handle: handle, label: label, is_private: is_private };
    tok.count += 1;
    return true;
}

inline fn open_session(tok: HsmToken&) {
    tok.session_open = true;
}

inline fn login(tok: HsmToken&, pin: const u8[:]) -> i64 {
    if !tok.session_open {
        return 1;
    }
    if !crypto_pkcs11_core::ct_eq(tok.pin[..], pin) {
        tok.logged_in = false;
        return 3;
    }
    tok.logged_in = true;
    return 0;
}

inline fn close_session(tok: HsmToken&) {
    tok.session_open = false;
    tok.logged_in = false;
}

inline fn find_key(tok: HsmToken&, label: const u8[:], out_handle: i64&) -> i64 {
    out_handle = 0;
    if !tok.session_open {
        return 1;
    }
    for i in tok.count {
        let obj = tok.objects[(i) & 7];
        if obj.label[..] == label {
            if obj.is_private && !tok.logged_in {
                return 2;
            }
            out_handle = obj.handle;
            return 0;
        }
    }
    return 4;
}
