package status

import (
	"strings"
	"testing"
)

func TestRenderHome(t *testing.T) {
	out := Render("")
	for _, want := range []string{NoticeTitle, "How to use this vault", "-chainid " + ChainID + " -pool " + VaultPath, "No transactions yet"} {
		if !strings.Contains(out, want) {
			t.Errorf("home page is missing %q", want)
		}
	}
}
