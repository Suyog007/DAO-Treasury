// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title DAOTreasury - A simple DAO treasury with proposal-based governance
/// @notice Token holders can create proposals, vote, and execute approved ETH transfers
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

    constructor(address _governanceToken) {
        governanceToken = IERC20(_governanceToken);
    }

    receive() external payable {}

    function createProposal(
        string calldata _title,
        string calldata _description,
        address _recipient,
        uint256 _amount,
        uint256 _votingPeriod
    ) external returns (uint256) {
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
}
