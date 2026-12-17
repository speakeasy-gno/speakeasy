// PKGPATH: gno.land/r/test
package test

import "gno.land/r/speakeasy/vault"

// The realm page of a fresh vault: no fee, no provider, the default keys
// and status lines.
func main() {
	println(vault.Render(""))
}

// Output:
// # Speakeasy vault
//
// Private payments in GNOT: deposit any amount, pay a speakeasy1 address with sender, recipient and amount hidden, and withdraw to any address.
//
// | | |
// |---|---|
// | Notes in tree | 0 |
// | Awaiting insertion | 0 |
// | Transactions | 0 |
// | Held for notes | 0 GNOT |
// | Current root | `2c324b764b7279a48b62c4b5c269c0b417b41373d745df3146177cada964c943` |
//
// ## What it does
//
// - **Private sends.** Pay any speakeasy1 address. The chain records that a valid transaction happened, not who paid whom or how much.
// - **Any amount in, any amount out.** Deposit any amount, split and combine notes freely, and withdraw any amount to any address.
// - **Relayers that cannot cheat.** A relayer can submit your withdrawal and pay its gas, so a fresh address needs no funds. Its fee, the amount and the recipient are fixed inside your proof, so it cannot change them.
// - **Proofs from your own device.** Your wallet makes a Groth16 zero knowledge proof from your secret key, and this realm checks it in plain Gno with `crypto/bn254`. No operator, server or bridge sits in between.
// - **Viewing keys for audits.** Share a read-only key with an auditor or accountant. They see your payments, the proofs guarantee that what they see matches the chain, and they can never spend.
// - **Recovery from one key.** Every note is stored on chain, encrypted to its owner, so a wallet rebuilds its whole balance from the Secret Recovery Key alone.
//
// ## This deployment
//
// - **No owner.** No admin, pause, upgrade or withdrawal key. Funds leave only with a valid zero knowledge proof.
// - **Protocol fee:** none.
// - **Deposit limits:** none.
// - **Association-set provider:** none.
// - **Proving keys:** from a multi-party setup ceremony held on 2026-12-02 with 3 contributors, each on their own device, built on the Perpetual Powers of Tau phase 1 and sealed with drand quicknet round 34484578. The keys are sound if any one contributor discarded their secret, and anyone can check the published transcript. This was a testnet ceremony; mainnet will get a new one.
// - **Status:** A prototype, not audited at the time of deployment. Not for real funds.
// - **Privacy limits:** deposits are public. Timing, unusual amounts and a small number of users can link a deposit to a withdrawal. Nodes and relayers see IP addresses; use Tor to hide yours.
//
// ## Links
//
// - [Web app](https://usespeakeasy.app)
// - [Code on GitHub](https://github.com/speakeasy-gno/speakeasy)
// - [Whitepaper (PDF)](https://github.com/speakeasy-gno/speakeasy/blob/main/docs/paper/speakeasy.pdf)
