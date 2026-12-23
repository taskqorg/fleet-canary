package check97

import (
	"net/http"
	"os"
	"testing"
)

func TestDigits(t *testing.T) {
	for account, want := range map[int64]int64{
		1:                  95,
		794:                44,
		1234567890:         92,
		539007547034:       78,
		123456789012345678: 88,
		987654321098765432: 46,
	} {
		if got := Digits(account); got != want {
			t.Errorf("Digits(%d) = %d, want %d", account, got, want)
		}
	}
}

// TestProxyAnswers needs the network. It runs only with CANARY_LIVE=1.
func TestProxyAnswers(t *testing.T) {
	if os.Getenv("CANARY_LIVE") != "1" {
		t.Skip("CANARY_LIVE is not set")
	}
	r, err := http.Get("https://proxy.golang.org/golang.org/x/text/@v/list")
	if err != nil {
		t.Fatal(err)
	}
	defer r.Body.Close()
	if r.StatusCode != http.StatusOK {
		t.Fatalf("status %d", r.StatusCode)
	}
}
