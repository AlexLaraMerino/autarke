#!/usr/bin/env python3
"""Interactive offline deterministic recovery. No trace mode or secret arguments."""
import getpass
import sys
import warnings
from recovery.cli_core import recover, normalize_domain, ProtocolError

TEXT = {
    "en": {
        "help": "Usage: python recovery_cli.py [--lang en|es] [--help]\nInteractive TTY only. No secret arguments, trace mode, persistence or network.",
        "banner": "Autarké Recovery · autarke/v1 · domain-v1\nEXPERIMENTAL: public fictional seeds only. No independent audit.\nA modified tool or compromised device can steal your seed.\nTerminal recordings, scrollback and process memory may retain data.",
        "tty": "An interactive terminal is required. Redirected input/output is refused.",
        "domain": "Derivation domain: ", "www": "Remove one leading www.? [y/N]: ",
        "preview": "Canonical derivation domain: ", "username": "Exact username (hidden, empty allowed): ",
        "revision": "Revision [1]: ",
        "profile": "Profile [1 Standard / 2 Extended / 3 Compatible / 4 PIN; default 1]: ",
        "seed": "24 English BIP39 words (hidden; one line): ",
        "warning": "Username contains edge whitespace or invisible characters; preserved exactly.",
        "pin": "A 6-digit PIN has only one million possibilities; the service must limit attempts.",
        "done": "Recovered. No keys or intermediate values are displayed.",
        "show": "Type SHOW to display the password once; Enter to discard: ",
        "word": "SHOW", "password": "Password: ",
        "finish": "Session ended. Memory erasure and terminal-history deletion cannot be guaranteed.",
        "invalid": "Recovery failed: invalid input. No password displayed.",
        "cancel": "Cancelled. No password displayed.",
        "args": "Invalid arguments. Use --help. / Argumentos no válidos. Usa --help."
    },
    "es": {
        "help": "Uso: python recovery_cli.py [--lang en|es] [--help]\nSolo terminal interactiva. Sin argumentos secretos, trazas, persistencia ni red.",
        "banner": "Autarké Recovery · autarke/v1 · domain-v1\nEXPERIMENTAL: solo semillas públicas ficticias. Sin auditoría independiente.\nUna herramienta manipulada o un dispositivo comprometido puede robar la semilla.\nLas grabaciones, el historial de pantalla y la memoria pueden conservar datos.",
        "tty": "Hace falta una terminal interactiva. Se rechazan entradas y salidas redirigidas.",
        "domain": "Dominio de derivación: ", "www": "¿Eliminar un prefijo www.? [s/N]: ",
        "preview": "Dominio canónico de derivación: ", "username": "Usuario exacto (oculto, puede estar vacío): ",
        "revision": "Revisión [1]: ",
        "profile": "Perfil [1 Estándar / 2 Ampliado / 3 Compatible / 4 PIN; predeterminado 1]: ",
        "seed": "24 palabras inglesas BIP39 (ocultas; una línea): ",
        "warning": "El usuario tiene espacios extremos o invisibles; se conserva exactamente.",
        "pin": "Un PIN de 6 cifras solo tiene un millón de posibilidades; el servicio debe limitar intentos.",
        "done": "Contraseña recuperada. No se muestran claves ni valores intermedios.",
        "show": "Escribe MOSTRAR para ver la contraseña una vez; Enter para descartarla: ",
        "word": "MOSTRAR", "password": "Contraseña: ",
        "finish": "Sesión terminada. No se garantiza borrar memoria ni historial de pantalla.",
        "invalid": "La recuperación falló: entrada no válida. No se muestra contraseña.",
        "cancel": "Cancelado. No se muestra contraseña.",
        "args": "Argumentos no válidos. Usa --help. / Invalid arguments. Use --help."
    }
}


def main(argv=None):
    args = list(sys.argv[1:] if argv is None else argv)
    language = "en"
    if "--lang" in args:
        i = args.index("--lang")
        if i+1 >= len(args) or args[i+1] not in TEXT:
            print(TEXT["en"]["args"], file=sys.stderr)
            return 2
        language = args[i+1]
        del args[i:i+2]
    text = TEXT[language]
    if args == ["--help"]:
        print(text["help"])
        return 0
    if args:
        print(text["args"], file=sys.stderr)
        return 2
    if not sys.stdin.isatty() or not sys.stdout.isatty():
        print(text["tty"], file=sys.stderr)
        return 2
    print(text["banner"])
    request = result = mnemonic = None
    try:
        domain = input(text["domain"])
        choice = input(text["www"])
        allowed = ("", "n", "N", "y", "Y") if language == "en" else ("", "n", "N", "s", "S")
        if choice not in allowed:
            raise ProtocolError("invalid_domain")
        strip = choice.lower() in ("y", "s")
        print(text["preview"] + normalize_domain(domain, strip))
        with warnings.catch_warnings():
            warnings.simplefilter("error", getpass.GetPassWarning)
            username = getpass.getpass(text["username"])
            revision_text = input(text["revision"]) or "1"
            if not revision_text.isascii() or not revision_text.isdecimal() or len(revision_text) > 10:
                raise ProtocolError("invalid_revision")
            profile_choice = input(text["profile"]) or "1"
            if profile_choice not in ("1", "2", "3", "4"):
                raise ProtocolError("invalid_profile")
            profile = ("standard-v1", "extended-v1", "compatible-v1", "pin-v1")[int(profile_choice)-1]
            mnemonic = getpass.getpass(text["seed"])
        request = {"mnemonic": mnemonic, "domain": domain, "username": username,
                   "revision": int(revision_text), "profile": profile, "strip_www": strip}
        result = recover(request)
        request.clear()
        mnemonic = None
        if result["warnings"]:
            print(text["warning"])
        if profile == "pin-v1":
            print(text["pin"])
        print(text["done"])
        if input(text["show"]) == text["word"]:
            print(text["password"] + result["password"])
        return 0
    except (KeyboardInterrupt, EOFError):
        print("\n" + text["cancel"])
        return 130
    except (ProtocolError, getpass.GetPassWarning, ValueError):
        print(text["invalid"], file=sys.stderr)
        return 2
    except Exception:
        print(text["invalid"], file=sys.stderr)
        return 2
    finally:
        try:
            import termios
            termios.tcflush(sys.stdin.fileno(),termios.TCIFLUSH)
        except (ImportError,OSError,ValueError):
            pass
        if isinstance(request, dict): request.clear()
        if isinstance(result, dict): result.clear()
        mnemonic = request = result = None
        print(text["finish"])


if __name__ == "__main__":
    raise SystemExit(main())
