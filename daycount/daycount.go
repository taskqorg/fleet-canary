// Package daycount counts the nights between two calendar days.
package daycount

import "time"

// Nights returns the number of nights from the midnight that starts one day to the midnight that starts a later one,
// both in the same place.
func Nights(from, to time.Time) int {
	midnight := func(t time.Time) time.Time {
		y, m, d := t.Date()
		return time.Date(y, m, d, 0, 0, 0, 0, time.UTC)
	}
	return int(midnight(to).Sub(midnight(from)).Hours() / 24)
}
