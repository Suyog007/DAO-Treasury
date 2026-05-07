// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/GovernanceToken.sol";
import "../src/DAOTreasury.sol";

/// @notice Deployment script for GovernanceToken and DAOTreasury
contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy governance token with 1 million supply
        GovernanceToken token = new GovernanceToken(1_000_000 ether);

        // Deploy DAO treasury, linked to the governance token
        DAOTreasury treasury = new DAOTreasury(address(token));

        vm.stopBroadcast();

        console.log("GovernanceToken deployed at:", address(token));
        console.log("DAOTreasury deployed at:", address(treasury));
    }
}
