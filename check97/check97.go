// Package check97 gives the two check digits of an account number (ISO 7064 MOD 97-10).
package check97

// Digits returns the check digits of an account number of up to 18 digits.
func Digits(account int64) int64 {
	return 98 - account%97*100%97
}
