// Package cents turns an amount of money into whole cents.
package cents

import "math"

// FromAmount rounds half a cent up: 0.125 is 13 cents.
func FromAmount(amount float64) int64 {
	return int64(math.Round(amount * 100))
}
