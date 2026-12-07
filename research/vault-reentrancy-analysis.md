
# Reentrancy Security Analysis – Vault Withdrawal

**Research Domain:** EVM / Smart Contract Security  
**Target:** Educational ShareVault Implementations  
**Language:** Solidity 0.8.24  
**Framework:** Foundry 1.10.1  
**Testing Type:** Adversarial Callback Testing  
**Status:** Reproducible Local Test Results

## 1. Executive Summary

This research evaluates the withdrawal behavior of two educational ETH vault implementations under a recursive withdrawal attempt.

The objective is to determine whether a malicious ETH receiver can recursively invoke the withdrawal function and extract more assets than its outstanding share entitlement.

Both implementations successfully rejected the tested recursive withdrawal attempt.

This research does not report a confirmed reentrancy vulnerability.

## 2. Scope

The assessment covers:

- `ShareVault.sol`
- `ShareVaultSecure.sol`
- Withdrawal state transitions
- Native ETH transfer behavior
- Recursive calls from an untrusted ETH receiver

The test focuses specifically on recursive invocation of the withdrawal function.

## 3. Threat Model

The attacker controls a contract that:

1. Deposits ETH into a vault.
2. Receives ETH during a withdrawal.
3. Executes a callback through its `receive()` function.
4. Attempts to invoke `withdraw()` again before the original transaction completes.

The attacker attempts to withdraw the same share entitlement more than once.

## 4. Root Cause Analysis

Both implementations update the user's share balance and the global share supply before transferring ETH externally.

The relevant security pattern is:

**Checks → Effects → Interactions**

The withdrawal process:

1. Validates the requested share amount.
2. Calculates the corresponding ETH output.
3. Reduces the user's share balance.
4. Reduces `totalSupply`.
5. Emits the withdrawal event.
6. Transfers ETH to the recipient.

When the recipient's callback attempts a second withdrawal, its share balance has already been reduced.

The recursive call therefore fails with:

`InsufficientShares()`

The malicious receiver catches this failed recursive call while allowing the original withdrawal to complete.

## 5. Adversarial Test Design

A dedicated malicious receiver contract was implemented.

The receiver:

- Deposits 1 ETH.
- Records its initial share entitlement.
- Enables recursive withdrawal.
- Requests withdrawal of all its shares.
- Attempts another withdrawal from its ETH receive callback.
- Records the result and revert selector.

The test is executed independently against both vault implementations.

## 6. Verified Results

| Test | Result |
|---|---|
| Recursive withdrawal against ShareVault | PASS |
| Recursive withdrawal against ShareVaultSecure | PASS |

Both tests verified:

- Recursive withdrawal was attempted.
- The recursive call was rejected.
- The revert selector was `InsufficientShares()`.
- The receiver obtained exactly 1 ETH.
- Its remaining share balance was zero.
- Global share supply was zero.
- The vault ETH balance was zero.

## 7. Execution Environment

- Foundry: 1.10.1
- Solidity: 0.8.24
- Optimizer: Enabled
- Optimizer runs: 200
- Execution environment: Local EVM testing

Execution command:

```bash
forge test --match-contract ShareVaultReentrancyTest -vvv
```

## 8. Security Assessment

The tested withdrawal path demonstrates an effective checks-effects-interactions ordering.

The results show that updating share accounting before an external ETH transfer prevents the tested same-function recursive withdrawal.

The implementation does not rely on a dedicated `ReentrancyGuard` modifier.

## 9. Limitations

This assessment is not an exhaustive reentrancy audit.

The following scenarios were not covered:

- Cross-function reentrancy
- ERC-20 callback behavior
- ERC-777 token hooks
- Malicious external strategy callbacks
- Reentrancy involving multiple contracts
- Complex nested protocol interactions
- Production deployment and chain-fork validation

The results should not be interpreted as proof of complete reentrancy resistance.

## 10. Conclusion

The tested withdrawal implementation successfully rejected the specified recursive withdrawal scenario in both educational vault versions.

This research demonstrates adversarial callback testing, state-transition analysis, and verification of checks-effects-interactions ordering.

Further testing is required before making broader security claims.

---

**Author:** Permit Sentinel

**Research Focus:** EVM Security | Solidity | DeFi | Foundry | Reentrancy Analysis

*Educational security research. Not a formal production audit.*
