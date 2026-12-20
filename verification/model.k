import std;
import crypto_pkcs11 from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for sess in 2 {
        for pin_ok in 2 {
            for want_priv in 2 {
                for key_exists in 2 {
                    var tok = crypto_pkcs11::HsmToken { .. };
                    assert(crypto_pkcs11::register_object(tok, 10, "priv", true));
                    assert(crypto_pkcs11::register_object(tok, 20, "pub", false));
                    if sess == 1 {
                        crypto_pkcs11::open_session(tok);
                        let _ = crypto_pkcs11::login(tok, if pin_ok == 1 { "1234" } else { "0000" });
                    }
                    let label = if key_exists == 0 { "none" } else if want_priv == 1 { "priv" } else { "pub" };
                    let expected = sess == 1 && key_exists == 1 && (want_priv == 0 || pin_ok == 1);
                    var h: i64 = 99;
                    let rc = crypto_pkcs11::find_key(tok, label, h);
                    let actual = rc == 0;
                    let want_h = if want_priv == 1 { 10 } else { 20 };
                    let post = if expected { h == want_h } else { h == 0 && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
