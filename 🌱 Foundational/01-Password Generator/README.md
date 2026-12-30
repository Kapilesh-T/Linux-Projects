<img width="480" height="380" alt="Screenshot" src="Screenshot.png" />
# Linux Password Generator

[Repository home](../../README.md) · [Architecture](../../docs/architecture.md)

A Bash password generator that creates random passwords of a chosen
length (4–128), shows a strength indicator, and can copy the password to
the clipboard or save it to a file.

[Project wiki](https://github.com/Kapilesh-T/Linux-Projects/wiki/01-Password-Generator) · [Project gallery](https://kapilesh-t.github.io/Linux-Projects/)


## Features

* Random characters from `/dev/urandom`
* Guarantees at least one uppercase, lowercase, digit, and special
  character in every password
* Length-based educational strength indicator (not an entropy estimate or security guarantee)
* Clipboard copy (`xclip` / `xsel` on Linux, `clip` on Windows)
* Save or append to `generated_password.txt`
* Loop to generate several passwords per run

## Requirements

* Bash
* Linux or Git Bash on Windows

Optional — for clipboard support:

```bash
sudo apt install xclip        # Ubuntu / Debian
sudo dnf install xclip        # Fedora
sudo pacman -S xclip          # Arch
```

## Usage

```bash
chmod +x password_generator.sh
./password_generator.sh
```

Example session (trimmed):

```text
╔══════════════════════════════════════════╗
║        Welcome to Password Generator     ║
╚══════════════════════════════════════════╝

  Enter desired password length (4 - 128): 14

  Password : K7#mQ2@xL9!pW
  Strength : ███████░░░  Strong
```

## Testing and limitations

Run `bash tests/test_password_generator.sh` from this directory. The regression suite uses synthetic passwords and a stub clipboard backend; a failed clipboard copy or file save is reported and produces a nonzero session exit status. The plaintext save feature is for trusted private directories only. Clipboard contents may be retained by other applications; clear them after use. The script cannot guarantee erasure from clipboard managers, terminal history or memory. The length indicator is educational, not a strength guarantee. Use a password manager for real credentials.

## Notes

* Password length is validated as an integer between 4 and 128.
* Each password contains at least one uppercase, lowercase, digit, and
  special character, then the characters are shuffled so the guaranteed
  ones are not grouped at the start.
* The hyphen in the special-character set must be last — otherwise `tr`
  treats `()-_` as a character range.
* Optional saved passwords remain plaintext. The script restricts file permissions and rejects obvious unsafe output paths on Linux; this is not encrypted storage or protection against concurrent local path changes. Use a password manager for real credentials. The output file is ignored by Git when run in the project directory.

## License

MIT — see [LICENSE](../../LICENSE).

---

## Maintainer links

[GitHub](https://github.com/Kapilesh-T) · [Portfolio](https://kapilesh-t.github.io/Kapilesh-T/) · [LinkedIn](https://www.linkedin.com/in/kapilesh-t/) · [Google Developer](https://g.dev/kapilesht) · [NVIDIA Developer Forums](https://forums.developer.nvidia.com/u/kapilesh) · [GitLab](https://gitlab.com/tkapilesh2008) · [DEV Community](https://dev.to/kapilesh) · [ORCID](https://orcid.org/0009-0007-7786-8739)
