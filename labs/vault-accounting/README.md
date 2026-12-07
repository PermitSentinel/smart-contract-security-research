
# Vault Accounting Security Lab

**Research Domain:** Smart Contract Security / DeFi  
**Language:** Solidity 0.8.24  
**Framework:** Foundry 1.10.1  
**Optimizer:** Enabled (200 runs)  
**Environment:** Local EVM Testing  
**Status:** Reproducible Educational Security Research

## 1. Overview

This laboratory investigates donation-based share price manipulation in a simplified ETH vault.

It demonstrates how an attacker can manipulate the initial exchange rate, causing a victim to receive zero shares despite depositing assets.

Two implementations are evaluated:

- `ShareVault.sol`: Intentionally vulnerable reference implementation.
- `ShareVaultSecure.sol`: Hardened educational implementation using virtual assets, virtual shares, slippage protection, and full-precision arithmetic.

The laboratory demonstrates vulnerability reproduction, mitigation analysis, adversarial testing, and financial impact validation.

This is an educational research project, not a production audit or a claim that either implementation is production-ready.

## 2. Vulnerability: Donation-Based Share Inflation

The vulnerable implementation calculates shares using:

```solidity
sharesMinted = (msg.value * totalSupply) / assetsBefore;
```

An attacker can manipulate the exchange rate through an initial deposit followed by a direct ETH donation.

### Attack Scenario

1. Attacker deposits 1 wei.
2. Attacker donates 1 ETH directly to the vault.
3. Victim deposits 1 ETH.
4. Integer division causes the victim to receive zero shares.
5. Attacker withdraws the assets represented by the initial share.

### Demonstrated Impact

The laboratory reproduces a scenario in which the attacker receives the victim's deposited ETH while retaining the effect of the initial donation.

This confirms the vulnerability in the intentionally vulnerable educational implementation.

## 3. Mitigation Approach

The hardened implementation introduces:

- Virtual assets.
- Virtual shares.
- Zero-share deposit rejection.
- Minimum shares-out protection.
- Minimum assets-out protection.
- Full-precision multiplication and division.
- Checks-effects-interactions ordering.

The virtual accounting offsets reduce the profitability of donation-based inflation attacks in the tested scenario.

The mitigation is evaluated against the same general attack sequence used against the vulnerable implementation.

## 4. Experimental Results

### 4.1 Vulnerable Implementation

| Test | Result |
|---|---|
| Donation inflation attack | PASS |
| Normal deposit and withdrawal | PASS |

The attack test reproduces zero-share victim deposits and unauthorized extraction of assets in the educational implementation.

### 4.2 Hardened Implementation

| Test | Result |
|---|---|
| Victim receives nonzero shares | PASS |
| Attacker experiences a loss in the tested scenario | PASS |
| Victim withdrawal and residual accounting | PASS |
| Deposit slippage protection | PASS |
| Withdrawal slippage protection | PASS |

### 4.3 Fuzz Testing

Two fuzz properties were evaluated with 1,000 runs each.

| Property | Fuzz Runs | Result |
|---|---:|---|
| Donation cannot create a successful zero-share deposit | 1,000 | PASS |
| Successful deposits cannot underpay requested shares | 1,000 | PASS |

Total fuzz executions: 2,000.

The tests cover bounded input ranges and are not an exhaustive proof of all possible contract behaviors.

### 4.4 Stateful Invariant Testing

The hardened vault was evaluated using Foundry stateful invariant testing.

**Configuration:**

- Invariant runs: 128
- Sequence depth: 32
- Total handler calls: 4,096
- Tracked actors: 3
- Unexpected reverts: 0

**Verified invariants:**

| Invariant | Result |
|---|---|
| Total supply equals the sum of tracked user shares | PASS |
| Nonzero share supply requires nonzero vault assets | PASS |

Handler operations:

- Deposit
- Direct ETH donation
- Partial and full withdrawal

The distribution of operations is randomized and may differ between executions.

### 4.5 Reentrancy Testing

An adversarial ETH receiver was implemented to attempt recursive withdrawal during the withdrawal callback.

| Implementation | Test | Result |
|---|---|---|
| ShareVault | Recursive withdrawal rejected | PASS |
| ShareVaultSecure | Recursive withdrawal rejected | PASS |

Both tests verified:

- Recursive withdrawal was attempted.
- The recursive call was rejected with `InsufficientShares()`.
- The attacker received exactly the original 1 ETH deposit.
- User shares and total supply were reduced correctly.
- The vault had no remaining ETH after the tested withdrawal.

This only validates the specified same-function recursive withdrawal scenario. It does not establish resistance to all reentrancy attack classes.

## 5. Exact Financial Outcome

For the specific donation attack scenario against the hardened implementation:

- Attacker's initial balance: 1 ETH + 1 wei
- Attacker's initial deposit: 1 wei
- Attacker's donation: 1 ETH
- Victim's deposit: 1 ETH
- Attacker's withdrawal: 0.5 ETH + 1 wei
- Attacker's net loss: 0.5 ETH
- Victim's withdrawal: 1 ETH - 1 wei
- Residual vault balance: 0.5 ETH + 1 wei

The residual balance reflects the virtual accounting offsets. It is not redeemable by the two exiting actors in this tested scenario.

The treatment and recovery policy for residual assets is an important design consideration.

These figures apply only to this specific test configuration.

## 6. Build and Test

### Requirements

- Foundry 1.10.1
- Solidity 0.8.24
- Linux development environment

### Clean Build

```bash
forge clean
forge build --force -vvv
```

### Full Test Suite

```bash
forge test --fuzz-runs 1000 -vvv
```

### Independent Fuzz Testing

```bash
forge test \
  --match-contract ShareVaultFuzzTest \
  --fuzz-runs 1000 \
  -vvv
```

### Stateful Invariant Testing

```bash
forge test \
  --match-contract ShareVaultInvariantTest \
  -vvv
```

### Reentrancy Testing

```bash
forge test \
  --match-contract ShareVaultReentrancyTest \
  -vvv
```

### Verified Test Results

The repository was cloned from GitHub and tested in a clean local environment.

| Metric | Verified Result |
|---|---:|
| Test suites | 5 |
| Foundry test entries passed | 12 |
| Failed | 0 |
| Fuzz executions | 2,000 |
| Invariant runs | 128 |
| Invariant sequence depth | 32 |
| Invariant handler calls | 4,096 |
| Unexpected invariant reverts | 0 |

The invariant suite additionally verified two independent properties.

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

This laboratory uses native ETH and a simplified single-vault accounting model.

The current implementation and tests do not provide exhaustive coverage of:

- ERC-20 token behavior and callback hooks.
- External yield strategies.
- Multi-asset accounting.
- Oracle integrations.
- Production access-control architectures.
- Cross-function and cross-contract reentrancy.
- Denial-of-service scenarios.
- All possible integer and rounding boundaries.
- Production fork behavior.

The invariant tests cover three tracked actors and a bounded set of handler operations. The Fuzz tests also use bounded inputs.

The custom full-precision `mulDiv` implementation has not received an independent formal review.

The virtual accounting offsets introduce residual-asset behavior that requires careful consideration in a production design.

The mitigation is not a universal security guarantee.

## 9. Research Methodology

The research workflow consists of:

1. Architecture and implementation review.
2. Identification of vulnerable accounting operations.
3. Construction of reproducible attack scenarios.
4. Measurement of attacker and victim financial outcomes.
5. Development of an independent mitigation.
6. Replay of the attack against the modified implementation.
7. Fuzz and stateful invariant testing.
8. Adversarial callback testing.
9. Documentation of evidence and limitations.

---

**Author:** Independent Smart Contract Security Researcher

**Focus:** Solidity | EVM | DeFi Security | Foundry | Vulnerability Research

*This project is an educational security laboratory. It does not constitute a formal audit of any production protocol.*
