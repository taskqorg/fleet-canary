// Package cents turns an amount of money into whole cents.
package cents

import (
	"math"
	"strconv"
)

// FromAmount rounds half a cent up: 0.125 is 13 cents.
//
// The product amount*100 is first trimmed to six decimals, so binary
// float error (8.575*100 = 857.4999999999999) cannot push a half cent down.
func FromAmount(amount float64) int64 {
	scaled, _ := strconv.ParseFloat(strconv.FormatFloat(amount*100, 'f', 6, 64), 64)
	return int64(math.Round(scaled))
}
