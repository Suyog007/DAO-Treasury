// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title GovernanceToken - Simple ERC20 token for DAO voting power
/// @notice Token balance determines voting power in the DAO Treasury
contract GovernanceToken is ERC20 {
    constructor(uint256 initialSupply) ERC20("DAO Governance Token", "DGOV") {
        // Mint the entire initial supply to the deployer
        _mint(msg.sender, initialSupply);
    }
}
