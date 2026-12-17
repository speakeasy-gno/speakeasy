# Mainnet deployment (Gnome Tavern)

Gnome Tavern asks for entries to be live on gno.land mainnet, so the
vault also goes on gnoland-1 as a **hackathon deployment**: the same vault
code as on onyx, with deposit limits set at deploy. It is not the
production launch; [Before real funds](../README.md#before-real-funds)
still lists what that needs.

## Status

**Pending.** Nothing is deployed on mainnet yet. The realm paths, the
transaction and the package approval go here once the deploy is done.

| | |
|---|---|
| Vault | `gno.land/r/<deployer address>/speakeasy/v0` (pending) |
| Status page | `gno.land/r/<deployer address>/speakeasy/status` (pending) |
| Chain | gnoland-1, gno v1.9.0 |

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
[Bob](https://gno.land/r/nym-bobkit001) (`gno.land/p/nym-bobkit001/...`,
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
  -pool gno.land/r/<deployer address>/speakeasy/v0 -amount 1
```

The web app at https://usespeakeasy.app runs on onyx. It finds its vault
from its configuration (chain, node and vault path), so it can offer this
vault as a mainnet network without a new realm. Withdrawals to a fresh
address need a relayer on mainnet; until one runs, withdraw from your own
funded address.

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
