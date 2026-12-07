
// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "../src/ShareVault.sol";
import "../src/ShareVaultSecure.sol";

interface IReentrantVault {
    function deposit() external payable returns (uint256);
    function withdraw(uint256 sharesToBurn) external returns (uint256);
    function shares(address account) external view returns (uint256);
    function totalSupply() external view returns (uint256);
    function totalAssets() external view returns (uint256);
}

/// @notice Malicious receiver attempting recursive withdrawal.
contract ReentrantVaultActor {
    IReentrantVault public immutable vault;

    uint256 public reentryShares;

    bool public reentryEnabled;
    bool public reentryAttempted;
    bool public reentrySucceeded;

    bytes4 public reentryRevertSelector;

    constructor(IReentrantVault _vault) {
        vault = _vault;
    }

    /// @notice Deposit ETH into the target vault.
    function deposit(uint256 assets) external {
        vault.deposit{value: assets}();
    }

    /// @notice Arm the receiver to attempt one recursive withdrawal.
    function armReentrancy() external {
        uint256 currentShares = vault.shares(address(this));

        require(currentShares > 0, "NO_SHARES");

        reentryShares = currentShares;
        reentryEnabled = true;
    }

    /// @notice Withdraw all currently owned shares.
    function attackWithdraw() external {
        uint256 currentShares = vault.shares(address(this));

        require(currentShares > 0, "NO_SHARES");

        vault.withdraw(currentShares);
    }

    /// @notice Attempt reentrancy when receiving ETH.
    receive() external payable {
        if (reentryEnabled && !reentryAttempted) {
            reentryAttempted = true;

            (bool success, bytes memory returnData) =
                address(vault).call(
                    abi.encodeWithSelector(
                        IReentrantVault.withdraw.selector,
                        reentryShares
                    )
                );

            reentrySucceeded = success;

            if (!success && returnData.length >= 4) {
                bytes4 selector;

                assembly {
                    selector := mload(add(returnData, 32))
                }

                reentryRevertSelector = selector;
            }
        }
    }
}

interface VmReentrancy {
    function deal(address account, uint256 newBalance) external;
}

/// @notice Reentrancy tests for both educational vault implementations.
contract ShareVaultReentrancyTest {
    address private constant HEVM_ADDRESS =
        address(uint160(uint256(keccak256("hevm cheat code"))));

    VmReentrancy private constant vm =
        VmReentrancy(HEVM_ADDRESS);

    bytes4 private constant INSUFFICIENT_SHARES_SELECTOR =
        bytes4(keccak256("InsufficientShares()"));

    function testVulnerableVaultRejectsRecursiveWithdrawal() external {
        ShareVault vault = new ShareVault();

        _assertReentrancyRejected(
            IReentrantVault(address(vault))
        );
    }

    function testSecureVaultRejectsRecursiveWithdrawal() external {
        ShareVaultSecure vault = new ShareVaultSecure();

        _assertReentrancyRejected(
            IReentrantVault(address(vault))
        );
    }

    function _assertReentrancyRejected(
        IReentrantVault vault
    ) internal {
        ReentrantVaultActor attacker =
            new ReentrantVaultActor(vault);

        vm.deal(address(attacker), 1 ether);

        // 1. Attacker makes a normal deposit.
        attacker.deposit(1 ether);

        uint256 initialShares =
            vault.shares(address(attacker));

        require(
            initialShares > 0,
            "INITIAL_SHARES_MISSING"
        );

        require(
            vault.totalAssets() == 1 ether,
            "INITIAL_ASSETS_INCORRECT"
        );

        // 2. Arm the malicious receiver.
        attacker.armReentrancy();

        // 3. Trigger withdrawal and recursive callback.
        attacker.attackWithdraw();

        // 4. Verify the recursive call was attempted.
        require(
            attacker.reentryAttempted(),
            "REENTRY_WAS_NOT_ATTEMPTED"
        );

        // 5. The recursive withdrawal must fail.
        require(
            !attacker.reentrySucceeded(),
            "REENTRANCY_SUCCEEDED"
        );

        require(
            attacker.reentryRevertSelector() ==
                INSUFFICIENT_SHARES_SELECTOR,
            "UNEXPECTED_REENTRANCY_ERROR"
        );

        // 6. Verify the attacker received exactly the original deposit.
        require(
            address(attacker).balance == 1 ether,
            "ATTACKER_RECEIVED_UNEXPECTED_AMOUNT"
        );

        require(
            vault.shares(address(attacker)) == 0,
            "ATTACKER_SHARES_NOT_BURNED"
        );

        require(
            vault.totalSupply() == 0,
            "TOTAL_SUPPLY_NOT_ZERO"
        );

        require(
            vault.totalAssets() == 0,
            "VAULT_BALANCE_NOT_ZERO"
        );
    }
}
