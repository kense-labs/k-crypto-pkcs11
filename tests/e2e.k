import std;
import crypto_pkcs11 from "..";

fn main() {
    var tok = crypto_pkcs11::HsmToken { .. };
    assert(crypto_pkcs11::register_object(tok, 101, "sign-priv", true));
    assert(crypto_pkcs11::register_object(tok, 102, "sign-pub", false));

    var h: i64 = 0;
    assert(crypto_pkcs11::find_key(tok, "sign-pub", h) == 1);
    crypto_pkcs11::open_session(tok);
    assert(crypto_pkcs11::find_key(tok, "sign-pub", h) == 0 && h == 102);

    // Private key blocked before login
    let rc_l = crypto_pkcs11::find_key(tok, "sign-priv", h);
    assert(rc_l == 2 && h == 0 && crypto_pkcs11::pkcs11_diagnostic(rc_l) == "login_required");

    assert(crypto_pkcs11::login(tok, "1234") == 0);
    assert(crypto_pkcs11::find_key(tok, "sign-priv", h) == 0 && h == 101);
    crypto_pkcs11::close_session(tok);
    assert(!tok.logged_in && crypto_pkcs11::find_key(tok, "sign-priv", h) == 1);

    // Invalid register, closed-session login, bad PIN length, missing object & diagnostics
    assert(!crypto_pkcs11::register_object(tok, 0, "bad", false));
    assert(crypto_pkcs11::login(tok, "1234") == 1);
    crypto_pkcs11::open_session(tok);
    assert(crypto_pkcs11::login(tok, "bad") == 3 && !tok.logged_in);
    assert(crypto_pkcs11::find_key(tok, "missing", h) == 4);
    assert(crypto_pkcs11::pkcs11_diagnostic(3) == "invalid_pin");
    assert(crypto_pkcs11::pkcs11_diagnostic(4) == "object_not_found");
    print("E2E OK");
}
