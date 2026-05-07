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
        assertEq(treasury.createProposal("Fund Dev", "Pay dev", recipient, 1 ether, VOTING_PERIOD), 1);
    }
    function test_RevertCreateProposal_NoTokens() public {
        vm.prank(makeAddr("x"));
        vm.expectRevert("Must hold governance tokens");
        treasury.createProposal("T", "D", recipient, 1 ether, VOTING_PERIOD);
    }
    function test_RevertCreateProposal_ZeroAmount() public {
        vm.prank(alice);
        vm.expectRevert("Amount must be > 0");
        treasury.createProposal("T", "D", recipient, 0, VOTING_PERIOD);
    }
    function test_VoteYes() public {
        vm.prank(alice); treasury.createProposal("T", "D", recipient, 1 ether, VOTING_PERIOD);
        vm.prank(alice); treasury.vote(1, true);
        assertEq(treasury.getProposal(1).yesVotes, 600_000 ether);
    }
    function test_VoteNo() public {
        vm.prank(alice); treasury.createProposal("T", "D", recipient, 1 ether, VOTING_PERIOD);
        vm.prank(bob); treasury.vote(1, false);
        assertEq(treasury.getProposal(1).noVotes, 400_000 ether);
    }
    function test_RevertDoubleVote() public {
        vm.prank(alice); treasury.createProposal("T", "D", recipient, 1 ether, VOTING_PERIOD);
        vm.prank(alice); treasury.vote(1, true);
        vm.prank(alice); vm.expectRevert("Already voted"); treasury.vote(1, true);
    }
    function test_RevertVoteAfterDeadline() public {
        vm.prank(alice); treasury.createProposal("T", "D", recipient, 1 ether, VOTING_PERIOD);
        vm.warp(block.timestamp + VOTING_PERIOD + 1);
        vm.prank(alice); vm.expectRevert("Voting period ended"); treasury.vote(1, true);
    }

    function test_ExecutePassedProposal() public {
        vm.prank(alice);
        treasury.createProposal("Fund Dev", "Desc", recipient, 1 ether, VOTING_PERIOD);
        vm.prank(alice); treasury.vote(1, true);
        vm.prank(bob); treasury.vote(1, false);
        vm.warp(block.timestamp + VOTING_PERIOD + 1);
        uint256 before = recipient.balance;
        treasury.executeProposal(1);
        assertEq(recipient.balance, before + 1 ether);
        assertTrue(treasury.getProposal(1).executed);
    }

    function test_RevertExecuteBeforeDeadline() public {
        vm.prank(alice); treasury.createProposal("T", "D", recipient, 1 ether, VOTING_PERIOD);
        vm.prank(alice); treasury.vote(1, true);
        vm.expectRevert("Voting not ended");
        treasury.executeProposal(1);
    }

    function test_RevertExecuteFailedProposal() public {
        vm.prank(alice); treasury.createProposal("T", "D", recipient, 1 ether, VOTING_PERIOD);
        vm.prank(bob); treasury.vote(1, false);
        vm.warp(block.timestamp + VOTING_PERIOD + 1);
        vm.expectRevert("Proposal did not pass");
        treasury.executeProposal(1);
    }

    function test_RevertDoubleExecution() public {
        vm.prank(alice); treasury.createProposal("T", "D", recipient, 1 ether, VOTING_PERIOD);
        vm.prank(alice); treasury.vote(1, true);
        vm.warp(block.timestamp + VOTING_PERIOD + 1);
        treasury.executeProposal(1);
        vm.expectRevert("Already executed");
        treasury.executeProposal(1);
    }
}
