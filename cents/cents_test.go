package cents

import (
	"net/http"
	"os"
	"testing"
)

func TestFromAmount(t *testing.T) {
	for amount, want := range map[float64]int64{
		0.125: 13, 2.5: 250, 19.99: 1999, 10.235: 1024, 8.575: 858, 16.415: 1642,
	} {
		if got := FromAmount(amount); got != want {
			t.Errorf("FromAmount(%v) = %d, want %d", amount, got, want)
		}
	}
}

// TestProxyAnswers needs the network. It runs only with CENTS_LIVE=1.
func TestProxyAnswers(t *testing.T) {
	if os.Getenv("CENTS_LIVE") != "1" {
		t.Skip("CENTS_LIVE is not set")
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
