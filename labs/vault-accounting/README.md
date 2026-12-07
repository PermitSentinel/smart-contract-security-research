
# Vault Accounting Security Lab

**Domain:** Smart Contract Security / DeFi  
**Solidity:** 0.8.24  
**Framework:** Foundry 1.10.1  
**Optimizer:** Enabled (200 runs)  
**Environment:** Local EVM Testing  
**Status:** Reproducible Educational Security Research

## 1. Overview

This laboratory investigates donation-based share price manipulation in a simplified ETH vault.

Two implementations are evaluated:

- `ShareVault.sol`: Intentionally vulnerable reference implementation.
- `ShareVaultSecure.sol`: Hardened educational implementation.

The project demonstrates vulnerability reproduction, mitigation analysis, fuzz testing, stateful invariant testing, and adversarial reentrancy testing.

This is an educational research project, not a production audit.

## 2. Donation-Based Share Inflation

The vulnerable implementation calculates shares using:

```solidity
sharesMinted = (msg.value * totalSupply) / assetsBefore;
```

An attacker can manipulate the initial exchange rate using a small deposit followed by a direct ETH donation.

### Attack Sequence

1. Attacker deposits 1 wei.
2. Attacker donates 1 ETH.
3. Victim deposits 1 ETH.
4. Integer division results in zero victim shares.
5. Attacker withdraws the assets represented by the initial share.

This scenario is reproduced in the local Foundry test environment.

## 3. Mitigation

The hardened educational implementation includes:

- Virtual assets and virtual shares.
- Zero-share deposit rejection.
- Deposit minimum-shares protection.
- Withdrawal minimum-assets protection.
- Full-precision multiplication and division.
- Checks-effects-interactions ordering.

The mitigation reduces the profitability of the tested donation-based inflation scenario. It does not constitute a universal security guarantee.

## 4. Verified Experimental Results

The repository was cloned from GitHub and tested in a clean local environment.

### 4.1 Test Suite Summary

| Test suite | Test entries |
|---|---:|
| ShareVaultTest | 2 |
| ShareVaultSecureTest | 5 |
| ShareVaultFuzzTest | 2 |
| ShareVaultInvariantTest | 1 |
| ShareVaultReentrancyTest | 2 |
| Total | 12 |

**Recorded results:**
- Passed: 12
- Failed: 0
- Fuzz executions: 2,000
- Stateful invariant runs: 128
- Sequence depth: 32
- Invariant handler calls: 4,096
- Unexpected invariant reverts: 0

The invariant suite additionally checked two independent properties.

### 4.2 Fuzz Testing

Two properties were evaluated with 1,000 runs each:

| Property | Result |
|---|---|
| Successful deposit cannot create zero shares | PASS |
| Successful deposit respects minimum requested shares | PASS |

Input ranges are bounded; these tests are not exhaustive.

### 4.3 Stateful Invariant Testing

The following properties were verified:

| Invariant | Result |
|---|---|
| Total supply equals the sum of tracked user shares | PASS |
| Nonzero share supply requires nonzero vault assets | PASS |

Three independent actors performed randomized deposits, donations, and withdrawals through a bounded handler.

### 4.4 Reentrancy Testing

An adversarial ETH receiver attempted recursive withdrawals against both implementations.

| Implementation | Result |
|---|---|
| ShareVault | PASS |
| ShareVaultSecure | PASS |

Both recursive attempts were rejected with `InsufficientShares()`.

This only validates the tested same-function withdrawal scenario.

## 5. Financial Impact in the Tested Scenario

For the specific donation attack scenario against the hardened implementation:

| Metric | Result |
|---|---:|
| Attacker's initial balance | 1 ETH + 1 wei |
| Attacker's initial deposit | 1 wei |
| Attacker's donation | 1 ETH |
| Victim's deposit | 1 ETH |
| Attacker's withdrawal | 0.5 ETH + 1 wei |
| Attacker's net loss | 0.5 ETH |
| Victim's withdrawal | 1 ETH - 1 wei |
| Residual vault balance | 0.5 ETH + 1 wei |

The residual balance reflects the virtual accounting offsets and is not redeemable by the two exiting actors in this test scenario.

These figures are specific to this experiment.

## 6. Build and Test

Requirements:
- Solidity 0.8.24
- Foundry 1.10.1

Clean build:

```bash
forge clean
forge build --force -vvv
```

Full test suite:

```bash
forge test --fuzz-runs 1000 -vvv
```

Independent invariant test:

```bash
forge test --match-contract ShareVaultInvariantTest -vvv
```

Reentrancy test:

```bash
forge test --match-contract ShareVaultReentrancyTest -vvv
```

## 7. Project Structure

```text
vault-accounting/
├── README.md
├── foundry.toml
├── src/
│   ├── ShareVault.sol
│   └── ShareVaultSecure.sol
└── test/
    ├── ShareVault.t.sol
    ├── ShareVaultSecure.t.sol
    ├── ShareVaultFuzz.t.sol
    ├── ShareVaultInvariant.t.sol
    └── ShareVaultReentrancy.t.sol
```

## 8. Limitations and Further Research

This laboratory uses a simplified native ETH vault model.

Further research is required for:

- ERC-20 token behavior and callback hooks.
- External yield strategies.
- Multi-asset accounting.
- Oracle integration.
- Production access-control architectures.
- Cross-function and cross-contract reentrancy.
- Denial-of-service scenarios.
- Broader arithmetic boundary testing.
- Production fork validation.

The custom `mulDiv` implementation has not received an independent formal review.

The virtual accounting offsets also introduce residual-asset behavior that requires careful design consideration.

## 9. Methodology

1. Architecture and trust-boundary review.
2. Asset-flow analysis.
3. Vulnerability hypothesis development.
4. Reproducible attack construction.
5. Financial impact measurement.
6. Mitigation and regression testing.
7. Fuzz and invariant testing.
8. Adversarial callback testing.
9. Documentation of evidence and limitations.

---

**Author:** Independent Smart Contract Security Researcher

**Focus:** Solidity | EVM | DeFi Security | Foundry | Vulnerability Research

*Educational security research. Not a formal production audit.*
