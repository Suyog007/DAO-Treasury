// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title DAOTreasury - A simple DAO treasury with proposal-based governance
/// @notice Token holders can create proposals, vote, and execute approved ETH transfers
contract DAOTreasury {
    // -------------------------------------------------------------------------
    // State Variables
    // -------------------------------------------------------------------------

    IERC20 public governanceToken;
    uint256 public proposalCount;

    struct Proposal {
        uint256 id;
        string title;
        string description;
        address recipient;
        uint256 amount;
        uint256 deadline;
        uint256 yesVotes;
        uint256 noVotes;
        bool executed;
    }

    /// @notice proposalId => Proposal
    mapping(uint256 => Proposal) public proposals;

    /// @notice proposalId => voter => hasVoted
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    // -------------------------------------------------------------------------
    // Events
    // -------------------------------------------------------------------------

    event ProposalCreated(
        uint256 indexed id,
        string title,
        address recipient,
        uint256 amount,
        uint256 deadline
    );

    event Voted(uint256 indexed proposalId, address indexed voter, bool support, uint256 weight);

    event ProposalExecuted(uint256 indexed id, address recipient, uint256 amount);

    // -------------------------------------------------------------------------
    // Constructor
    // -------------------------------------------------------------------------

    constructor(address _governanceToken) {
        governanceToken = IERC20(_governanceToken);
    }

    // -------------------------------------------------------------------------
    // Receive ETH
    // -------------------------------------------------------------------------

    /// @notice Allows the treasury to receive ETH
    receive() external payable {}

    // -------------------------------------------------------------------------
    // Core Functions
    // -------------------------------------------------------------------------

    /// @notice Create a new proposal to send ETH from the treasury
    /// @param _title Short title for the proposal
    /// @param _description Longer description of what the proposal does
    /// @param _recipient Address that will receive ETH if proposal passes
    /// @param _amount Amount of ETH (in wei) to send
    /// @param _votingPeriod Duration in seconds for how long voting is open
    function createProposal(
        string calldata _title,
        string calldata _description,
        address _recipient,
        uint256 _amount,
        uint256 _votingPeriod
    ) external returns (uint256) {
        // Only token holders can create proposals
        require(governanceToken.balanceOf(msg.sender) > 0, "Must hold governance tokens");
        require(_recipient != address(0), "Invalid recipient");
        require(_amount > 0, "Amount must be > 0");
        require(_votingPeriod > 0, "Voting period must be > 0");

        proposalCount++;
        uint256 newId = proposalCount;

        proposals[newId] = Proposal({
            id: newId,
            title: _title,
            description: _description,
            recipient: _recipient,
            amount: _amount,
            deadline: block.timestamp + _votingPeriod,
            yesVotes: 0,
            noVotes: 0,
            executed: false
        });

        emit ProposalCreated(newId, _title, _recipient, _amount, block.timestamp + _votingPeriod);

        return newId;
    }

    /// @notice Vote on a proposal. Voting weight = token balance at time of vote
    /// @param _proposalId The ID of the proposal to vote on
    /// @param _support true = YES, false = NO
    function vote(uint256 _proposalId, bool _support) external {
        Proposal storage proposal = proposals[_proposalId];

        require(proposal.id != 0, "Proposal does not exist");
        require(block.timestamp < proposal.deadline, "Voting period ended");
        require(!hasVoted[_proposalId][msg.sender], "Already voted");

        uint256 weight = governanceToken.balanceOf(msg.sender);
        require(weight > 0, "No voting power");

        hasVoted[_proposalId][msg.sender] = true;

        if (_support) {
            proposal.yesVotes += weight;
        } else {
            proposal.noVotes += weight;
        }

        emit Voted(_proposalId, msg.sender, _support, weight);
    }

    /// @notice Execute a passed proposal after its deadline
    /// @param _proposalId The ID of the proposal to execute
    function executeProposal(uint256 _proposalId) external {
        Proposal storage proposal = proposals[_proposalId];

        require(proposal.id != 0, "Proposal does not exist");
        require(block.timestamp >= proposal.deadline, "Voting not ended");
        require(!proposal.executed, "Already executed");
        require(proposal.yesVotes > proposal.noVotes, "Proposal did not pass");
        require(address(this).balance >= proposal.amount, "Insufficient treasury balance");

        proposal.executed = true;

        // Send ETH to the recipient
        (bool success, ) = proposal.recipient.call{value: proposal.amount}("");
        require(success, "ETH transfer failed");

        emit ProposalExecuted(_proposalId, proposal.recipient, proposal.amount);
    }

    // -------------------------------------------------------------------------
    // View Functions
    // -------------------------------------------------------------------------

    /// @notice Get full details of a proposal
    function getProposal(uint256 _proposalId) external view returns (Proposal memory) {
        return proposals[_proposalId];
    }

    /// @notice Get the treasury's ETH balance
    function getTreasuryBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
