# Vault Accounting Security Lab

**Research Domain:** Smart Contract Security / DeFi  
**Language:** Solidity 0.8.24  
**Framework:** Foundry 1.10.1  
**Environment:** Local EVM Testing  
**Status:** Reproducible Educational Security Research

## 1. Overview

This laboratory investigates donation-based share price manipulation in a simplified ETH vault.

It demonstrates how an attacker can manipulate the initial exchange rate of a vault, causing a victim to receive zero shares despite depositing assets.

Two implementations are evaluated:

- `ShareVault.sol`: Intentionally vulnerable reference implementation.
- `ShareVaultSecure.sol`: Hardened educational implementation using virtual assets, virtual shares, and slippage protection.

The objective is to demonstrate vulnerability reproduction, mitigation analysis, and financial impact validation through executable Foundry tests.

This is an educational research project, not a production audit or a claim that either implementation is production-ready.

## 2. Vulnerability: Donation-Based Share Inflation

The vulnerable implementation calculates shares using:

```solidity
sharesMinted = (msg.value * totalSupply) / assetsBefore;
```

An attacker can manipulate the exchange rate by making an initial deposit followed by a direct ETH donation.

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

The virtual accounting offsets reduce the profitability of donation-based inflation attacks.

The mitigation is evaluated against the same general attack sequence used against the vulnerable implementation.

## 4. Experimental Results

### Vulnerable Implementation

| Test | Result |
|---|---|
| Donation inflation attack | PASS |
| Normal deposit and withdrawal | PASS |

The attack test reproduces zero-share victim deposits and unauthorized extraction of assets in the intentionally vulnerable educational implementation.

### Hardened Implementation

| Test | Result |
|---|---|
| Victim receives nonzero shares | PASS |
| Attacker experiences a loss in the tested scenario | PASS |
| Victim withdrawal and residual accounting | PASS |
| Deposit slippage protection | PASS |
| Withdrawal slippage protection | PASS |

### Fuzz Testing

Two fuzz properties were evaluated with 1,000 runs each:

| Property | Fuzz Runs | Result |
|---|---:|---|
| Donation cannot create a successful zero-share deposit | 1,000 | PASS |
| Successful deposits cannot underpay requested shares | 1,000 | PASS |

The fuzz tests cover bounded input ranges and are not an exhaustive proof of all possible contract behaviors.

### Exact Financial Outcome

For the specific donation attack scenario:

- Attacker's initial balance: 1 ETH + 1 wei
- Attacker's initial deposit: 1 wei
- Attacker's donation: 1 ETH
- Victim's deposit: 1 ETH
- Attacker's withdrawal: 0.5 ETH + 1 wei
- Attacker's net loss: 0.5 ETH
- Victim's withdrawal: 1 ETH - 1 wei
- Residual vault balance: 0.5 ETH + 1 wei

The residual balance reflects the virtual accounting offsets and is not withdrawable through the implemented user withdrawal mechanism.

These figures apply only to the tested scenario.


### Stateful Invariant Testing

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

**Handler operations:**

- Deposit
- Direct ETH donation
- Partial and full withdrawal

All 4,096 handler calls completed without unexpected reverts in the recorded run.

The exact distribution of operations is randomized and may differ between executions.

**Execution command:**

```bash
forge test --match-contract ShareVaultInvariantTest -vvv
```

This test evaluates bounded state transitions involving three tracked actors. It does not establish exhaustive correctness, economic solvency under all possible conditions, or security against every external interaction.


**Handler operations:**

| Operation | Calls |
|---|---:|
| Deposit | 1,359 |
| Donation | 1,394 |
| Withdraw | 1,343 |
| Total | 4,096 |

**Verified invariants:**

| Invariant | Result |
|---|---|
| Total supply equals the sum of tracked user shares | PASS |
| Nonzero share supply requires nonzero vault assets | PASS |

All 4,096 handler calls completed without unexpected reverts.

The test uses bounded native ETH operations and three independent test actors. It does not establish exhaustive correctness or cover external strategies, ERC-20 behavior, or arbitrary production protocol integrations.

**Execution command:**

```bash
forge test --match-contract ShareVaultInvariantTest -vvv
```



## 5. Build and Test

Requirements:

- Foundry
- Solidity 0.8.24

Execute:

```bash

forge clean
forge build --force -vvv

# Full deterministic and fuzz test suite
forge test --fuzz-runs 1000 -vvv

# Run fuzz tests independently
forge test \
  --match-contract ShareVaultFuzzTest \
  --fuzz-runs 1000 \
  -vvv

```

### Verified Test Results

The repository was cloned from GitHub and tested in a clean local environment.

- Compiler: Solidity 0.8.24
- Optimizer: Enabled
- Optimizer runs: 200
- Test suites: 2
- Total tests: 7
- Passed: 7
- Failed: 0

## 6. Project Structure

```text
vault-accounting/
├── README.md
├── foundry.toml
├── src/
│   ├── ShareVault.sol
│   └── ShareVaultSecure.sol
└── test/
    ├── ShareVault.t.sol
    └── ShareVaultSecure.t.sol
```

## 7. Limitations

This laboratory uses native ETH and a simplified single-vault accounting model.

It does not cover:

- ERC-20 token behavior
- External yield strategies
- Multi-asset accounting
- Oracle integrations
- Production access-control architectures
- Stateful fuzzing and exhaustive invariant verification
- All possible reentrancy and denial-of-service scenarios

The mitigation is not a universal security guarantee.

The custom full-precision arithmetic implementation and the hardened vault require further independent review before any production use.

## 8. Research Methodology

The research workflow consists of:

1. Identifying the vulnerable accounting operation.
2. Constructing a reproducible attack scenario.
3. Measuring attacker and victim financial outcomes.
4. Developing an independent mitigation.
5. Replaying the attack against the modified implementation.
6. Verifying exact accounting values and slippage constraints.
7. Documenting limitations and reproducibility requirements.

---

**Author:** Permit Sentinel

**Focus:** Solidity | EVM | DeFi Security | Foundry | Vulnerability Research

*This project is an educational security laboratory. It does not constitute a formal audit of any production protocol.*
