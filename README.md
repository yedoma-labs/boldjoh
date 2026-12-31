# boldjoh

Shows what expires next: signing certificates, Xcode provisioning profiles, TLS certificates, domains and dates of
your own. Before a release or a website fails because of it.

*Boldjoh* (болдьох) is Sakha for deadline.

```sh
brew install yedoma-labs/tap/boldjoh
```

```console
$ boldjoh
     IN  EXPIRES     WHAT         NAME
     9d  2027-01-09  profile      com.example.shop AppStore
    46d  2027-02-15  tls          example.com
    86d  2027-03-27  domain       example.com

12 more after 90 days (--all lists them)
```

Provisioning profiles and the certificates in your keychain that have a private key are found on their own. Other
certificates and profiles can be named: `boldjoh push.pem`.

## Your list

Servers, domains and everything else go into `~/.config/boldjoh.conf`, one on each line:

```
tls example.com
tls mail.example.com:993
domain example.com
date 2027-03-01 example.de
file ~/certificates/push.pem
```

Not every registry says when a domain expires, the one of `.de` does not. Write such a domain down as a `date`.

## Warnings

`boldjoh --within 30` exits with 1 if something expires within 30 days or has expired, for example in a daily job:

```sh
boldjoh --within 30 > /tmp/boldjoh.txt || open /tmp/boldjoh.txt
```

| Exit status | Meaning |
| --- | --- |
| 0 | nothing to do |
| 1 | something expires within the days of `--within` |
| 2 | wrong usage, or a line of the list that cannot be read |
| 3 | something could not be checked, standard error says what |

`--json` prints everything for scripts.

## Good to know

- It only reads, and never touches private keys.
- `tls` shows the end of validity of the certificate that the server sends. It does not check whether the certificate is
  trusted. `domain` asks [rdap.org](https://rdap.org), so that service learns the names of the domains in your list.
- Of several certificates or profiles with the same name only the longest valid one counts.
- `.p12` files are not read, as they need a password.
- `tls` needs `openssl` and `domain` needs `curl`. macOS has both.

## Building

Needs [Blood](https://github.com/anomalyco/blood) 0.0.28.

```sh
blood check && blood lint && blood test
blood build boldjoh.main --release -o boldjoh
scripts/test-program.sh ./boldjoh
```

## License

MIT
