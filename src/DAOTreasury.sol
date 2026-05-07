// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DAOTreasury {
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

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    event ProposalCreated(uint256 indexed id, string title, address recipient, uint256 amount, uint256 deadline);
    event Voted(uint256 indexed proposalId, address indexed voter, bool support, uint256 weight);
    event ProposalExecuted(uint256 indexed id, address recipient, uint256 amount);

    constructor(address _governanceToken) { governanceToken = IERC20(_governanceToken); }
    receive() external payable {}

    function createProposal(
        string calldata _title, string calldata _description,
        address _recipient, uint256 _amount, uint256 _votingPeriod
    ) external returns (uint256) {
        require(governanceToken.balanceOf(msg.sender) > 0, "Must hold governance tokens");
        require(_recipient != address(0), "Invalid recipient");
        require(_amount > 0, "Amount must be > 0");
        require(_votingPeriod > 0, "Voting period must be > 0");
        proposalCount++;
        uint256 newId = proposalCount;
        proposals[newId] = Proposal(newId, _title, _description, _recipient, _amount, block.timestamp + _votingPeriod, 0, 0, false);
        emit ProposalCreated(newId, _title, _recipient, _amount, block.timestamp + _votingPeriod);
        return newId;
    }

    function vote(uint256 _proposalId, bool _support) external {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.id != 0, "Proposal does not exist");
        require(block.timestamp < proposal.deadline, "Voting period ended");
        require(!hasVoted[_proposalId][msg.sender], "Already voted");
        uint256 weight = governanceToken.balanceOf(msg.sender);
        require(weight > 0, "No voting power");
        hasVoted[_proposalId][msg.sender] = true;
        if (_support) { proposal.yesVotes += weight; } else { proposal.noVotes += weight; }
        emit Voted(_proposalId, msg.sender, _support, weight);
    }

    function executeProposal(uint256 _proposalId) external {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.id != 0, "Proposal does not exist");
        require(block.timestamp >= proposal.deadline, "Voting not ended");
        require(!proposal.executed, "Already executed");
        require(proposal.yesVotes > proposal.noVotes, "Proposal did not pass");
        require(address(this).balance >= proposal.amount, "Insufficient treasury balance");
        proposal.executed = true;
        (bool success, ) = proposal.recipient.call{value: proposal.amount}("");
        require(success, "ETH transfer failed");
        emit ProposalExecuted(_proposalId, proposal.recipient, proposal.amount);
    }
}
