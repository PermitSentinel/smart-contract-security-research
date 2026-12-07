
// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "../src/ShareVaultSecure.sol";

interface VmFuzz {
    function deal(address account, uint256 newBalance) external;
}

/// @notice Actor used to execute fuzzed vault operations.
contract FuzzVaultActor {
    ShareVaultSecure public immutable vault;

    constructor(ShareVaultSecure _vault) {
        vault = _vault;
    }

    function deposit(uint256 assets) external {
        vault.deposit{value: assets}();
    }

    function donate(uint256 assets) external {
        (bool success, ) = address(vault).call{value: assets}("");
        require(success, "DONATION_FAILED");
    }

    /// @notice Attempts a deposit while capturing expected reverts.
    function attemptDeposit(
        uint256 assets
    ) external returns (bool, bytes memory) {
        return address(vault).call{value: assets}(
            abi.encodeWithSignature("deposit()")
        );
    }

    /// @notice Attempts a deposit with a requested share minimum.
    function attemptDepositWithMin(
        uint256 assets,
        uint256 minSharesOut
    ) external returns (bool, bytes memory) {
        return address(vault).call{value: assets}(
            abi.encodeWithSignature(
                "deposit(uint256)",
                minSharesOut
            )
        );
    }

    receive() external payable {}
}

contract ShareVaultFuzzTest {
    address constant HEVM_ADDRESS =
        address(uint160(uint256(keccak256("hevm cheat code"))));

    VmFuzz constant vm = VmFuzz(HEVM_ADDRESS);

    /// @notice Fuzz donation and deposit combinations.
    ///
    /// Property:
    /// A successful deposit must never leave the victim
    /// with zero shares.
    ///
    /// If rounding produces zero shares, the vault must
    /// explicitly reject the deposit.
    function testFuzz_DonationCannotCreateSuccessfulZeroShareDeposit(
        uint96 seedRaw,
        uint96 donationRaw,
        uint96 victimRaw
    ) external {
        uint256 seed = uint256(seedRaw) + 1;
        uint256 donation = uint256(donationRaw);
        uint256 victimAssets = uint256(victimRaw) + 1;

        ShareVaultSecure vault = new ShareVaultSecure();

        FuzzVaultActor attacker = new FuzzVaultActor(vault);
        FuzzVaultActor victim = new FuzzVaultActor(vault);

        vm.deal(address(attacker), seed + donation);
        vm.deal(address(victim), victimAssets);

        attacker.deposit(seed);

        if (donation > 0) {
            attacker.donate(donation);
        }

        (bool success, bytes memory returnData) =
            victim.attemptDeposit(victimAssets);

        if (success) {
            require(
                vault.shares(address(victim)) > 0,
                "SUCCESSFUL_ZERO_SHARE_DEPOSIT"
            );
        } else {
            require(
                _selector(returnData) ==
                    ShareVaultSecure.ZeroShares.selector,
                "UNEXPECTED_DEPOSIT_REVERT"
            );

            require(
                vault.shares(address(victim)) == 0,
                "REVERTED_DEPOSIT_CHANGED_SHARES"
            );

            require(
                address(victim).balance == victimAssets,
                "REVERTED_DEPOSIT_LOST_ETH"
            );
        }

        require(
            vault.totalSupply() ==
                vault.shares(address(attacker)) +
                vault.shares(address(victim)),
            "SUPPLY_ACCOUNTING_MISMATCH"
        );

        uint256 expectedAssets =
            seed + donation + (success ? victimAssets : 0);

        require(
            vault.totalAssets() == expectedAssets,
            "ASSET_ACCOUNTING_MISMATCH"
        );
    }

    /// @notice Fuzz user-selected minimum shares.
    ///
    /// Property:
    /// A successful deposit must mint at least the
    /// requested number of shares.
    function testFuzz_DepositNeverUnderpaysRequestedShares(
        uint96 assetsRaw,
        uint256 minSharesOut
    ) external {
        uint256 assets = uint256(assetsRaw) + 1;

        ShareVaultSecure vault = new ShareVaultSecure();
        FuzzVaultActor user = new FuzzVaultActor(vault);

        vm.deal(address(user), assets);

        (bool success, bytes memory returnData) =
            user.attemptDepositWithMin(assets, minSharesOut);

        if (success) {
            require(
                vault.shares(address(user)) >= minSharesOut,
                "DEPOSIT_UNDERPAID_MINIMUM_SHARES"
            );
        } else {
            require(
                _selector(returnData) ==
                    ShareVaultSecure.SlippageExceeded.selector,
                "UNEXPECTED_DEPOSIT_REVERT"
            );

            require(
                vault.totalSupply() == 0,
                "FAILED_DEPOSIT_CHANGED_SUPPLY"
            );

            require(
                vault.totalAssets() == 0,
                "FAILED_DEPOSIT_CHANGED_ASSETS"
            );

            require(
                address(user).balance == assets,
                "FAILED_DEPOSIT_LOST_ETH"
            );
        }
    }

    function _selector(
        bytes memory returnData
    ) internal pure returns (bytes4 selector) {
        if (returnData.length < 4) {
            return bytes4(0);
        }

        assembly {
            selector := mload(add(returnData, 32))
        }
    }
}
