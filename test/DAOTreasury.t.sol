// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/GovernanceToken.sol";
import "../src/DAOTreasury.sol";

contract DAOTreasuryTest is Test {
    GovernanceToken public token;
    DAOTreasury public treasury;

    address public deployer = address(this);
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");
    address public recipient = makeAddr("recipient");

    uint256 constant INITIAL_SUPPLY = 1_000_000 ether;
    uint256 constant VOTING_PERIOD = 3 days;

    function setUp() public {
        token = new GovernanceToken(INITIAL_SUPPLY);
        treasury = new DAOTreasury(address(token));
        token.transfer(alice, 600_000 ether);
        token.transfer(bob, 400_000 ether);
        vm.deal(address(treasury), 10 ether);
    }
}
