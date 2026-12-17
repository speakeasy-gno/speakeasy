package vault

import (
	"strings"
	"testing"
)

func TestLimitError(t *testing.T) {
	const g = 1_000_000 // 1 GNOT
	for _, c := range []struct {
		perWallet, total, prior, held, amount int64
		want                                  string // "" or a substring of the error
	}{
		{0, 0, 0, 0, 1 << 61, ""},                     // no limits
		{10 * g, 0, 0, 0, 10 * g, ""},                 // exactly the wallet limit
		{10 * g, 0, 0, 0, 10*g + 1, "per address"},    // just over it
		{10 * g, 0, 6 * g, 0, 4 * g, ""},              // fills the rest
		{10 * g, 0, 6 * g, 0, 5 * g, "already deposited: 6 GNOT"},
		{0, 1000 * g, 0, 999 * g, g, ""},              // exactly the total
		{0, 1000 * g, 0, 999 * g, g + 1, "total limit of 1000 GNOT"},
		{10 * g, 1000 * g, 0, 995 * g, 6 * g, "total limit"}, // wallet ok, total not
	} {
		got := limitError(c.perWallet, c.total, c.prior, c.held, c.amount)
		if (c.want == "") != (got == "") || !strings.Contains(got, c.want) {
			t.Errorf("limitError(%d, %d, %d, %d, %d) = %q, want %q", c.perWallet, c.total, c.prior, c.held, c.amount, got, c.want)
		}
	}
}

func TestLimitsDefaultOff(t *testing.T) {
	if MaxPerWallet != 0 || MaxTotal != 0 || Warning != "" || StatusPage != "" {
		t.Fatal("the source must deploy with no limits and no warning; speakeasy deploy sets them")
	}
	if limitsLine() != "none." || warningBlock() != "" || statusLink() != "" {
		t.Fatal("no limits should render as none, with no warning")
	}
	checkLimits(0, 0, 1<<61) // must not panic
}

func TestGroupThousands(t *testing.T) {
	for in, want := range map[string]string{"0": "0", "10": "10", "999": "999", "1000": "1,000", "1000.5": "1,000.5", "1234567": "1,234,567", "100000": "100,000"} {
		if got := groupThousands(in); got != want {
			t.Errorf("groupThousands(%q) = %q; want %q", in, got, want)
		}
	}
}
