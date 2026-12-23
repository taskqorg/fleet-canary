package daycount

import (
	"net/http"
	"os"
	"testing"
	"time"
)

func TestNights(t *testing.T) {
	place, err := time.LoadLocation("Asia/Nicosia")
	if err != nil {
		t.Fatal(err)
	}
	day := func(y int, m time.Month, d int) time.Time { return time.Date(y, m, d, 0, 0, 0, 0, place) }
	for _, c := range []struct {
		from, to time.Time
		want     int
	}{
		{day(2027, 1, 10), day(2027, 1, 17), 7},
		{day(2027, 3, 20), day(2027, 4, 3), 14},
		{day(2027, 10, 25), day(2027, 11, 8), 14},
	} {
		if got := Nights(c.from, c.to); got != c.want {
			t.Errorf("Nights(%s, %s) = %d, want %d", c.from.Format(time.DateOnly), c.to.Format(time.DateOnly), got, c.want)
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
