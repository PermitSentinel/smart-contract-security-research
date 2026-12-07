# Vault Accounting Security
## Invariant Analysis and Vulnerability Research

**Research Area:** DeFi / Smart Contract Security  
**Focus:** Solidity, EVM, Vault Accounting, Foundry  
**Document Type:** Security Research Methodology  
**Status:** Reference Research Note

---

## 1. Overview

Vault contracts manage user deposits, withdrawals, shares, protocol fees, and interactions with external strategies.

Accounting inconsistencies can create serious security risks, including incorrect share valuations, unauthorized asset extraction, incorrect withdrawal amounts, and insolvency.

This research note describes a methodology for analyzing accounting-related security properties in Solidity-based vault systems.

It is a reference methodology, not an audit report of a specific production protocol and does not claim a confirmed vulnerability.

## 2. Security Objectives

The review focuses on determining whether a vault maintains consistent accounting across its major state transitions.

The primary objectives are:

- Preserve consistency between recognized assets and accounting records.
- Prevent double-counting of deposits, fees, penalties, and strategy returns.
- Ensure withdrawals cannot improperly exceed a user's entitlement.
- Preserve accounting correctness during emergency operations.
- Identify inconsistencies caused by operation ordering.
- Validate behavior across repeated state transitions.

## 3. Attack Surface

The following operations deserve particular attention:

| Operation | Security Consideration |
|---|---|
| Deposit | Asset and share accounting |
| Withdrawal | Share-to-asset conversion |
| Harvest | Yield recognition and fee accounting |
| Rebalance | Asset movement between strategies |
| Emergency Exit | Correct accounting during exceptional states |
| Penalty Distribution | Avoiding duplicate recognition |
| Fee Collection | Correct separation of accrued and transferred fees |
| Strategy Interaction | Trust boundaries and external call behavior |

## 4. Accounting Invariants

### 4.1 Asset Recognition Consistency

The accounting model must accurately represent assets recognized by the protocol.

A useful abstract model is:

`A_recognized = A_idle + A_recoverable_strategy + A_valid_receivables`

The exact definition depends on the protocol's strategy valuation, liquidity assumptions, and treatment of outstanding liabilities.

A critical review question is whether each asset or receivable is recognized exactly once.

### 4.2 No Double Counting

Every financial event should affect accounting exactly once.

Examples requiring careful examination include:

- Yield distribution
- Penalty collection
- Strategy withdrawals
- Fee recognition
- Emergency asset recovery

A balance remaining in a contract must not automatically be treated as newly generated income.

### 4.3 Withdrawal Consistency

A withdrawal should reconcile:

- Shares burned
- Assets accounted for
- Fees deducted
- Actual assets transferred
- Remaining user entitlement

The review must account for rounding, withdrawal limits, and strategy liquidity.

### 4.4 State Transition Consistency

Repeated execution of valid operations must not gradually create an accounting discrepancy.

Important operation sequences include:

- Deposit → Withdraw
- Deposit → Harvest → Withdraw
- Lock → Break Lock → Penalty Distribution
- Rebalance → Emergency Exit
- Withdrawal → Fee Collection

These sequences should be tested independently and in combination.

## 5. Threat Model

The review considers the following potential threat sources:

- Unprivileged external users
- Users interacting through repeated transactions
- Malicious or unexpected external contract behavior
- Compromised or incorrectly configured privileged roles
- Strategy failures and partial asset recovery
- Rounding and precision-related edge cases

Privileged operations are evaluated according to the actual trust and authorization model of the target protocol.

## 6. Research Methodology

The research process follows these stages.

### Stage 1: Architecture Review

- Identify core contracts and their responsibilities.
- Map privileged roles and trust boundaries.
- Identify external dependencies.
- Review protocol documentation and known issues.

### Stage 2: Asset-Flow Analysis

Trace how assets move through:

- User deposits
- Vault balances
- Strategy contracts
- Harvest operations
- Fee recipients
- Withdrawal mechanisms

### Stage 3: State Transition Analysis

Review every operation that modifies:

- Total recognized assets
- User share balances
- Strategy balances
- Accrued fees
- Penalty balances
- Emergency withdrawal state

### Stage 4: Hypothesis Development

Formulate specific, testable security hypotheses.

Each hypothesis should identify:

- The relevant functions
- Initial state requirements
- Required permissions
- Expected behavior
- Actual observed behavior
- Potential impact

### Stage 5: Technical Validation

Use reproducible tests to evaluate the hypotheses.

Preferred techniques include:

- Foundry unit testing
- Stateful invariant testing
- Boundary-condition testing
- Transaction sequence testing
- Fork-based validation

For production vulnerability evidence, prioritize deployed contract bytecode, real dependencies, and actual network state. Do not rely on mocked contracts or mocked token behavior as proof of a production vulnerability.

### Stage 6: Reporting

A validated finding should contain:

1. Title
2. Severity rationale
3. Affected contracts and functions
4. Root cause
5. Preconditions
6. Exploit scenario
7. Impact
8. Reproducible proof of concept
9. Suggested remediation

## 7. Evidence Requirements

Every security finding should be supported by sufficient technical evidence.

For reproducibility, record:

- Repository commit hash
- Compiler version
- Dependency versions
- Chain ID
- Fork block number
- Relevant contract addresses
- Test command
- Test output

Unverified hypotheses must remain clearly distinguished from confirmed findings.

## 8. Common Analysis Mistakes

Several assumptions can lead to incorrect conclusions:

- Assuming `balanceOf(vault)` must always equal `totalAssets()`.
- Ignoring assets deployed into external strategies.
- Treating every balance change as profit.
- Ignoring rounding and decimal differences.
- Failing to account for accrued fees.
- Testing isolated functions without examining operation sequences.
- Reporting an issue without establishing a realistic attacker path.

The accounting model must be derived from the actual implementation rather than imposed as a universal assumption.

## 9. Conclusion

Vault accounting security requires understanding the complete lifecycle of assets, shares, fees, and liabilities.

Function-level review alone is insufficient when financial state is distributed across multiple contracts and operations.

A reliable security assessment should combine architecture review, asset-flow tracing, invariant analysis, and reproducible testing.

---

**Author:** Independent Smart Contract Security Researcher  
**Research Focus:** EVM, Solidity, DeFi Security, Foundry

*This document describes a research methodology and does not represent a completed audit or a confirmed vulnerability disclosure.*
