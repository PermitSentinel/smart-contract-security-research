
 // SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title ShareVault
/// @notice Educational vault for studying share accounting.
/// @dev INTENTIONALLY VULNERABLE. Never use in production.
///
/// Demonstrates donation-based share price manipulation
/// and zero-share deposit vulnerabilities.
contract ShareVault {
    mapping(address => uint256) public shares;

    uint256 public totalSupply;

    error ZeroAssets();
    error InsufficientShares();
    error EmptyVault();
    error TransferFailed();

    event Deposit(
        address indexed account,
        uint256 assets,
        uint256 sharesMinted
    );

    event Withdraw(
        address indexed account,
        uint256 sharesBurned,
        uint256 assetsReceived
    );

    event Donation(
        address indexed donor,
        uint256 assets
    );

    /// @notice Returns the vault's native ETH balance.
    function totalAssets() public view returns (uint256) {
        return address(this).balance;
    }

    /// @notice Deposits ETH and issues vault shares.
    /// @dev Intentionally omits a minimum-share-output check.
    function deposit() external payable returns (uint256 sharesMinted) {
        if (msg.value == 0) revert ZeroAssets();

        // msg.value is already included in address(this).balance.
        uint256 assetsBefore = address(this).balance - msg.value;

        if (totalSupply == 0) {
            sharesMinted = msg.value;
        } else {
            if (assetsBefore == 0) revert EmptyVault();

            // INTENTIONALLY VULNERABLE:
            // A direct donation can manipulate the exchange rate.
            sharesMinted =
                (msg.value * totalSupply) / assetsBefore;
        }

        // INTENTIONALLY VULNERABLE:
        // Zero-share deposits are not rejected.
        shares[msg.sender] += sharesMinted;
        totalSupply += sharesMinted;

        emit Deposit(msg.sender, msg.value, sharesMinted);
    }

    /// @notice Burns shares and transfers the corresponding ETH.
    function withdraw(
        uint256 sharesToBurn
    ) external returns (uint256 assetsOut) {
        if (
            sharesToBurn == 0 ||
            sharesToBurn > shares[msg.sender]
        ) {
            revert InsufficientShares();
        }

        uint256 supplyBefore = totalSupply;

        assetsOut =
            (sharesToBurn * address(this).balance) /
            supplyBefore;

        // Effects before external interaction.
        shares[msg.sender] -= sharesToBurn;
        totalSupply -= sharesToBurn;

        // Emit before external interaction to preserve log ordering.
        // If the transfer fails, this event is reverted as well.
        emit Withdraw(msg.sender, sharesToBurn, assetsOut);

        (bool success, ) = payable(msg.sender).call{
            value: assetsOut
        }("");

        if (!success) revert TransferFailed();
    }

    /// @notice Accepts direct ETH transfers and donations.
    receive() external payable {
        emit Donation(msg.sender, msg.value);
    }
}
