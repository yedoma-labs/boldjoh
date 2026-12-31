# Security Policy

## Supported Versions

Only the [latest release](https://github.com/yedoma-labs/boldjoh/releases/latest) receives fixes.

## Reporting a Vulnerability

Please report security issues privately with the ["Report a vulnerability"](https://github.com/yedoma-labs/boldjoh/security/advisories/new) form on GitHub. Do not open a public issue for security problems.

Please include:

- a description of the vulnerability
- steps to reproduce it
- the potential impact
- a suggested fix, if you have one

Remove names, team IDs and host names from the output before you attach it.

## Security Model

- **Reading only:** `boldjoh` writes no files and changes nothing in the keychain. It asks `/usr/bin/security` for certificates and the list of identities, never for private keys.
- **Network:** it connects only to the servers and domains in your list, with the system's `openssl` and `curl`. Domain names go to `rdap.org` and the registry it points to.
- **Host names** may hold only letters, digits, dots and hyphens and cannot start with a hyphen, so that a line of the list is never taken for an option.
- **Dependencies:** the program links only Blood's standard library.
- **Releases:** the macOS programs are signed and notarized. `SHA256SUMS` lists the checksums of all programs.

## Known Limitations

- **No trust check:** `boldjoh` reads the end of validity. It does not verify signatures, chains or host names. Do not use it to decide whether a certificate is genuine.
- **Helper programs:** `openssl` and `curl` are looked up on your `PATH`.
- **Blood is pre-alpha:** the program is built with [Blood](https://github.com/anomalyco/blood), which is young and changes quickly.
