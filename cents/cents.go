// Package cents turns an amount of money into whole cents.
package cents

import (
	"math/big"
	"strconv"
)

// FromAmount rounds half a cent up: 0.125 is 13 cents.
//
// It works on the shortest decimal that reads back as amount (8.575, not
// 8.5749999999999993), so float error in amount*100 cannot move a half cent
// and no tolerance is needed. Halves round away from zero.
func FromAmount(amount float64) int64 {
	r, _ := new(big.Rat).SetString(strconv.FormatFloat(amount, 'f', -1, 64))
	r.Mul(r, big.NewRat(100, 1))
	neg := r.Sign() < 0
	r.Abs(r)
	r.Add(r, big.NewRat(1, 2))
	n := new(big.Int).Div(r.Num(), r.Denom())
	if neg {
		n.Neg(n)
	}
	return n.Int64()
}
