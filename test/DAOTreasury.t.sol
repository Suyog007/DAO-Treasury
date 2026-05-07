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

    uint256 constant INITIAL_SUPPLY = 1_000_000 ether; // 1M tokens
    uint256 constant VOTING_PERIOD = 3 days;

    function setUp() public {
        // Deploy contracts
        token = new GovernanceToken(INITIAL_SUPPLY);
        treasury = new DAOTreasury(address(token));

        // Distribute tokens: alice gets 600k, bob gets 400k
        token.transfer(alice, 600_000 ether);
        token.transfer(bob, 400_000 ether);

        // Fund the treasury with 10 ETH
        vm.deal(address(treasury), 10 ether);
    }

    // -------------------------------------------------------------------------
    // Proposal Creation Tests
    // -------------------------------------------------------------------------

    function test_CreateProposal() public {
        vm.prank(alice);
        uint256 id = treasury.createProposal(
            "Fund Developer",
            "Pay developer for frontend work",
            recipient,
            1 ether,
            VOTING_PERIOD
        );

        assertEq(id, 1);
        assertEq(treasury.proposalCount(), 1);

        DAOTreasury.Proposal memory p = treasury.getProposal(1);
        assertEq(p.title, "Fund Developer");
        assertEq(p.recipient, recipient);
        assertEq(p.amount, 1 ether);
        assertEq(p.yesVotes, 0);
        assertEq(p.noVotes, 0);
        assertFalse(p.executed);
    }

    function test_RevertCreateProposal_NoTokens() public {
        address noTokens = makeAddr("noTokens");
        vm.prank(noTokens);
        vm.expectRevert("Must hold governance tokens");
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);
    }

    function test_RevertCreateProposal_ZeroAmount() public {
        vm.prank(alice);
        vm.expectRevert("Amount must be > 0");
        treasury.createProposal("Test", "Desc", recipient, 0, VOTING_PERIOD);
    }

    // -------------------------------------------------------------------------
    // Voting Tests
    // -------------------------------------------------------------------------

    function test_VoteYes() public {
        vm.prank(alice);
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);

        vm.prank(alice);
        treasury.vote(1, true);

        DAOTreasury.Proposal memory p = treasury.getProposal(1);
        assertEq(p.yesVotes, 600_000 ether);
        assertEq(p.noVotes, 0);
    }

    function test_VoteNo() public {
        vm.prank(alice);
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);

        vm.prank(bob);
        treasury.vote(1, false);

        DAOTreasury.Proposal memory p = treasury.getProposal(1);
        assertEq(p.yesVotes, 0);
        assertEq(p.noVotes, 400_000 ether);
    }

    function test_RevertDoubleVote() public {
        vm.prank(alice);
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);

        vm.prank(alice);
        treasury.vote(1, true);

        vm.prank(alice);
        vm.expectRevert("Already voted");
        treasury.vote(1, true);
    }

    function test_RevertVoteAfterDeadline() public {
        vm.prank(alice);
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);

        vm.warp(block.timestamp + VOTING_PERIOD + 1);

        vm.prank(alice);
        vm.expectRevert("Voting period ended");
        treasury.vote(1, true);
    }

    // -------------------------------------------------------------------------
    // Execution Tests
    // -------------------------------------------------------------------------

    function test_ExecutePassedProposal() public {
        vm.prank(alice);
        treasury.createProposal("Fund Dev", "Desc", recipient, 1 ether, VOTING_PERIOD);

        vm.prank(alice);
        treasury.vote(1, true);

        vm.prank(bob);
        treasury.vote(1, false);

        vm.warp(block.timestamp + VOTING_PERIOD + 1);

        uint256 recipientBalanceBefore = recipient.balance;
        treasury.executeProposal(1);

        assertEq(recipient.balance, recipientBalanceBefore + 1 ether);

        DAOTreasury.Proposal memory p = treasury.getProposal(1);
        assertTrue(p.executed);
    }

    function test_RevertExecuteBeforeDeadline() public {
        vm.prank(alice);
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);

        vm.prank(alice);
        treasury.vote(1, true);

        vm.expectRevert("Voting not ended");
        treasury.executeProposal(1);
    }

    function test_RevertExecuteFailedProposal() public {
        vm.prank(alice);
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);

        vm.prank(bob);
        treasury.vote(1, false);

        vm.warp(block.timestamp + VOTING_PERIOD + 1);

        vm.expectRevert("Proposal did not pass");
        treasury.executeProposal(1);
    }

    function test_RevertDoubleExecution() public {
        vm.prank(alice);
        treasury.createProposal("Test", "Desc", recipient, 1 ether, VOTING_PERIOD);

        vm.prank(alice);
        treasury.vote(1, true);

        vm.warp(block.timestamp + VOTING_PERIOD + 1);

        treasury.executeProposal(1);

        vm.expectRevert("Already executed");
        treasury.executeProposal(1);
    }

    // -------------------------------------------------------------------------
    // Treasury Balance Tests
    // -------------------------------------------------------------------------

    function test_TreasuryReceivesETH() public {
        assertEq(treasury.getTreasuryBalance(), 10 ether);

        vm.deal(address(this), 5 ether);
        (bool success, ) = address(treasury).call{value: 5 ether}("");
        assertTrue(success);

        assertEq(treasury.getTreasuryBalance(), 15 ether);
    }
}
