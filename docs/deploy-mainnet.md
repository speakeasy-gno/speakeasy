# Mainnet deployment (Gnome Tavern)

Gnome Tavern asks for entries to be live on gno.land mainnet, so the
vault also goes on gnoland-1 as a **hackathon deployment**: the same vault
code as on onyx, with deposit limits set at deploy. It is not the
production launch; [Before real funds](../README.md#before-real-funds)
still lists what that needs.

## Status

Deployed on 2026-12-17 from `g19m3rt0ahcfe9j75jnjyyk5p2uqfkd55n8vqsml`, the same account that deployed the
onyx vault. The vault is live; the status page has passed review and opens
once the mainnet approver ([gpas.gno.land](https://gpas.gno.land/)) enables
it. The mainnet relayer runs at https://relay.usespeakeasy.app/mainnet.

| | Vault | Status page |
|---|---|---|
| Realm | [gno.land/r/g19m3rt0ahcfe9j75jnjyyk5p2uqfkd55n8vqsml/speakeasy/v0](https://gno.land/r/g19m3rt0ahcfe9j75jnjyyk5p2uqfkd55n8vqsml/speakeasy/v0) | [gno.land/r/g19m3rt0ahcfe9j75jnjyyk5p2uqfkd55n8vqsml/speakeasy/status](https://gno.land/r/g19m3rt0ahcfe9j75jnjyyk5p2uqfkd55n8vqsml/speakeasy/status) |
| Transaction | `cb21dda172f2985da5616046463883553f97ee046f07f8b4c721472ff2531d89`, block 2,353,232 | `9386dcf7604bca142e781d6542604e57a5e394037a3ee1043a052b332b571acf`, block 2,353,235 |
| Gas used | 89,200,569 | 12,437,675 |
| Checked | all 12 files identical to the build from this repo | both files identical to the build |
| Package approval | enabled | passed review, enabling |
| Storage deposit | 34.18 GNOT (341,827 bytes) | |

Chain: gnoland-1, gno v1.9.0.

## What differs from the onyx vault

Only deploy-time settings. The circuits, the verifier, the proving keys
(`vk.gno` is byte for byte the onyx one) and the fee rate are the same.

| | onyx vault | mainnet hackathon vault |
|---|---|---|
| Deposit limit per address | none | 10 GNOT, counted over all of that address's deposits |
| Total limit | none | 1,000 GNOT held for notes at once |
| Warning at the top of its page | none | yes, text below |
| Link to a status page | none | yes, to its own status page realm |
| Protocol fee | 0.25% to `g19m3rt0ahcfe9j75jnjyyk5p2uqfkd55n8vqsml` | the same |
| Association-set provider | none | none |

**The limits exist only on this mainnet deployment.** They are off by
default in the source (`MaxPerWallet` and `MaxTotal` are 0 in
`realm/r/speakeasy/vault/limits.gno`), off on the onyx vault, and fixed for
the life of a deployment once it is deployed. They only refuse deposits:
withdrawals and private sends are never limited, so nobody can be locked
in by them. A deposit over a limit fails with a message saying which limit
and how much room is left.

The treasury is a single address, not the DAO or multisig that
[docs/deploy-onyx.md](deploy-onyx.md#treasury-on-mainnet) calls for on a
production mainnet vault. For a hackathon deployment capped at 1,000 GNOT
that is accepted; a production vault gets a multisig treasury.

## Texts on its realm page

Warning, shown first:

> Unaudited hackathon deployment for Gnome Tavern. It uses testnet proving
> keys and the BN254 curve, which the Ethereum Foundation now advises
> treating as insecure. Deposits are capped at 10 GNOT per address and
> 1,000 GNOT in total. Use it at your own risk.

Status line: "A Gnome Tavern hackathon deployment, not audited. Deposits
are capped at 10 GNOT per address and 1,000 GNOT in total."

## The status page

A second realm, `realm/r/speakeasy/status`, built with
[Bob](https://gno.land/r/nym-bobkit001/home) (`gno.land/p/nym-bobkit001/...`,
live on mainnet). It reads only what the vault already makes public:
totals, the latest transactions, charts and the verifying key digests. It
holds no state and has no sign buttons, because every action needs a proof
made on the user's own device. Its "How to use this vault" box gives the
command-line settings for this chain. The vault page links to it and it
links back.

## Using it

Every deposit, private send and withdrawal needs a Groth16 proof made on
your own device, so you use a Speakeasy client:

```sh
speakeasy vault deposit -remote https://rpc.gno.land -chainid gnoland-1 \
  -pool gno.land/r/g19m3rt0ahcfe9j75jnjyyk5p2uqfkd55n8vqsml/speakeasy/v0 -amount 1
```

The web app at https://usespeakeasy.app runs on onyx. It finds its vault
from its configuration (chain, node and vault path), so it can offer this
vault as a mainnet network without a new realm.

## The mainnet relayer

A relayer for this vault runs at https://relay.usespeakeasy.app/mainnet,
next to the onyx one. It is an API for the app and the command-line client,
so the base URL has no page; https://relay.usespeakeasy.app/mainnet/v1/vault/info
shows its address, fee, vault and chain. Pass it as the relayer URL to send
privately or withdraw to a fresh address without gas from a linked account.

## Storage deposit

gno.land takes the storage deposit (100 ugnot per stored byte) from the
deployer when the approver enables a package, not when it is uploaded. What
counts is the stored package, not the source: the vault's 67,885 bytes of
code stored as 341,827 bytes, a 34.18 GNOT deposit. If the deployer cannot
cover it, the enable fails and the package stays "passed" until the account
is funded and the approver tries again.

## How it is built

From a clean tree, with the deployer's address left as `{account}` so the
deploy page fills it in from the connected Adena wallet:

```sh
speakeasy deploy -out build/vault -pool 'gno.land/r/{account}/speakeasy/v0' \
  -src realm/r/speakeasy/vault -protocol-fee 0.25 -treasury g19m3rt0ahcfe9j75jnjyyk5p2uqfkd55n8vqsml \
  -max-per-wallet 10 -max-total 1000 -status-page 'gno.land/r/{account}/speakeasy/status' \
  -warning '<warning above>' -notice '<status line above>' -keys-note '<ceremony note>'

speakeasy deploy -out build/status -pool 'gno.land/r/{account}/speakeasy/status' \
  -src realm/r/speakeasy/status -vault 'gno.land/r/{account}/speakeasy/v0' \
  -remote https://rpc.gno.land -chainid gnoland-1 \
  -notice-title 'An unaudited hackathon deployment' -notice '<status page warning>'
```

`-out` writes the finished files and their SHA-256 instead of sending
them. The vault is sent first, then the status page, which imports it. On
mainnet each package activates once the approver enables it.
