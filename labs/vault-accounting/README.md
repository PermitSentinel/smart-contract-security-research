# Vault Share Accounting – Foundry Security Lab

**Category:** Smart Contract Security  
**Platform:** EVM  
**Language:** Solidity  
**Testing Framework:** Foundry  
**Research Focus:** Vault Accounting, Share Management, Invariant Testing

## 1. Overview

This laboratory demonstrates a systematic approach to testing accounting properties in Solidity-based vault contracts.

The objective is to examine how deposits, withdrawals, and share conversions affect the consistency of recorded assets and user ownership.

The project uses a self-contained educational vault implementation and reproducible Foundry tests.

It does not represent an audit of a production protocol or a confirmed vulnerability disclosure.

## 2. Security Objectives

The laboratory focuses on the following properties:

- Consistency between recorded assets and actual vault holdings.
- Correct share issuance during deposits.
- Correct asset redemption during withdrawals.
- Preservation of accounting consistency after repeated operations.
- Protection against unsupported direct asset transfers.
- Detection of rounding-related edge cases.

## 3. Testing Strategy

The implementation will be evaluated through:

**Functional Tests**
- Initial deposit
- Multiple deposits
- Partial withdrawal
- Full withdrawal

**Property-Based Tests**
- Deposit and withdrawal consistency
- Asset and share accounting
- Repeated transaction behavior
- Boundary-value analysis

**Accounting Invariant**

For this simplified vault, which holds all recognized assets directly and has no external strategies:

`totalAssets == address(vault).balance`

This invariant is specific to the laboratory model and must not be blindly applied to production vaults that manage external strategies or receivables.

## 4. Project Structure

```text
vault-accounting/
├── README.md
├── foundry.toml
├── src/
│   └── ShareVault.sol
└── test/
    └── ShareVault.t.sol
```

## 5. Execution

The laboratory is designed to run with Foundry.

```bash
forge build
forge test -vvv
```

## 6. Evidence and Reproducibility

Each test should be reproducible and include:

- Solidity compiler version
- Foundry version
- Test execution command
- Test results
- Relevant source code

No third-party protocol, mocked oracle, or mocked production dependency is used as evidence of a real-world vulnerability in this laboratory.

## 7. Research Scope

This project demonstrates practical security testing methodology and should be considered an educational reference implementation.

Any production vulnerability hypothesis requires independent validation against the actual target implementation and its relevant deployed dependencies.

---

**Author:** Independent Smart Contract Security Researcher

**Focus:** Solidity | EVM | Foundry | DeFi Security
