// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/GovernanceToken.sol";
import "../src/DAOTreasury.sol";

contract DAOTreasuryTest is Test {
    GovernanceToken public token;
    DAOTreasury public treasury;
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

    function test_CreateProposal() public {
        vm.prank(alice);
        uint256 id = treasury.createProposal("Fund Developer", "Pay dev for frontend", recipient, 1 ether, VOTING_PERIOD);
        assertEq(id, 1);
        DAOTreasury.Proposal memory p = treasury.getProposal(1);
        assertEq(p.title, "Fund Developer");
        assertEq(p.recipient, recipient);
        assertEq(p.amount, 1 ether);
        assertFalse(p.executed);
    }

    function test_RevertCreateProposal_NoTokens() public {
        vm.prank(makeAddr("noTokens"));
        vm.expectRevert("Must hold governance tokens");
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);
    }

    function test_RevertCreateProposal_ZeroAmount() public {
        vm.prank(alice);
        vm.expectRevert("Amount must be > 0");
        treasury.createProposal("Test", "Desc", recipient, 0, VOTING_PERIOD);
    }
}
