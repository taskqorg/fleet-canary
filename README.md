# fleet-canary

Throwaway repository for Fleet readiness checks. Fleet agents add one line per task to a file under `lines/`; the `check` workflow fails if any file there contains the word RED.

Go packages:

- [`cents/`](cents/) turns an amount of money into whole cents.
- [`check97/`](check97/) gives the two check digits of an account number (ISO 7064 MOD 97-10).
- [`daycount/`](daycount/) counts the nights between two calendar days.

The `check` workflow does not run their Go tests.
