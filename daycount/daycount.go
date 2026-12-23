// Package daycount counts the nights between two calendar days.
package daycount

import "time"

// Nights returns the number of nights from the midnight that starts one day to the midnight that starts a later one,
// both in the same place.
func Nights(from, to time.Time) int {
	return int(to.Sub(from).Hours() / 24)
}
