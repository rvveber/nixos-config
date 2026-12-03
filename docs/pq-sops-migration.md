# Migrating SOPS Secrets to Post-Quantum `age` Keys

This guide walks through migrating hosts from SSH-derived classical `age1...` keys to native post-quantum `age1pq1...` (`mlkem768x25519`) keys.

`age >= 1.3`, `sops >= 3.13`, and `sops-nix` (`filippo.io/age >= 1.3.1`) support `age1pq1...` natively—no external plugin is required.

## Prerequisites

- Keep `/etc/ssh/ssh_host_ed25519_key` on each host until re-encryption is complete, so `bin/edit-secrets` can decrypt existing secrets during rotation.
- Back up every newly generated private key outside the host before removing old recipients.

## 1. Generate a PQ host key on each host

Run on every host (`<host>`):

```sh
sudo install -d -m 0700 /etc/sops
sudo nix shell nixpkgs#age -c age-keygen -pq -o /etc/sops/age-key.txt
sudo chmod 0600 /etc/sops/age-key.txt
```

Print the new public key (`age1pq1...`) to copy into `.sops.yaml`:

```sh
sudo cat /etc/sops/age-key.txt | nix shell nixpkgs#age -c age-keygen -y
```

> Note: If you prefer another root-owned location (such as `/var/lib/sops-nix/key.txt`), update `AGE_KEY_PATH` in `bin/edit-secrets` and `sops.age.keyFile` in step 4 to match.

## 2. Update `.sops.yaml` recipients

Replace the classical `age1...` recipients with the new `age1pq1...` public keys in each owner config:

- `src/hosts/<host>/.sops.yaml` (the host key plus any admin/workstation keys that edit it)
- `src/users/<user>/.sops.yaml` (the host keys where that user is deployed)

## 3. Re-encrypt every `secrets.yaml`

Run from an authorized admin workstation (`bin/edit-secrets` reads both `/etc/sops/age-key.txt` and `/etc/ssh/ssh_host_ed25519_key` so it can decrypt classical secrets and re-encrypt to the new recipients):

```sh
./bin/edit-secrets src/hosts/<host>/secrets.yaml
./bin/edit-secrets src/users/<user>/secrets.yaml
```

Verify that the `sops.age` section in each `secrets.yaml` lists only `age1pq1...` recipients and `-> mlkem768x25519` headers, with no leftover classical `age1...` recipients.

## 4. Switch `sops-nix` to the PQ key file

Once **all** hosts have `/etc/sops/age-key.txt` and all `secrets.yaml` files are re-encrypted, update `src/module/host/add/application/sops.nix`:

```nix
sops.age.keyFile = "/etc/sops/age-key.txt";
```

Remove `sops.age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];`, then rebuild each host (`bin/build`).

## 5. Rotate exposed secret values (optional)

Because earlier Git commits still contain the same secrets encrypted under classical X25519 keys, rotate long-lived credentials stored in `secrets.yaml` (VPN keys, database/service passwords, API tokens) after switching to `age1pq1...`.
