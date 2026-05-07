# DAO Treasury Management Protocol

A minimal decentralized DAO where governance token holders can create proposals, vote, and execute approved ETH transfers from a shared treasury. Built on **Base Sepolia** testnet.

## Screenshots

### Dashboard
![Dashboard](images/dashboard.png)

### Proposals
![Proposals](images/proposals.png)

### Create Proposal
![Create Proposal](images/create-proposal.png)

## Tech Stack

- **Smart Contracts**: Solidity, Foundry, OpenZeppelin
- **Frontend**: Next.js, TypeScript, TailwindCSS, wagmi, viem

## Deployed Contracts (Base Sepolia)

| Contract | Address |
|----------|---------|
| GovernanceToken (DGOV) | `0x924c18858470962A893B43b6b9a1e24d8D5e04b2` |
| DAOTreasury | `0x0686EE0698aA815cD2FA84af11578b72Fad75F51` |

## Project Structure

```
dao_solidity/
├── src/                    # Solidity contracts
│   ├── GovernanceToken.sol # ERC20 governance token
│   └── DAOTreasury.sol     # Treasury + proposal logic
├── test/                   # Foundry tests
│   └── DAOTreasury.t.sol
├── script/                 # Deployment scripts
│   └── Deploy.s.sol
├── frontend/               # Next.js frontend
│   └── src/
│       ├── app/            # Pages (dashboard, proposals, create)
│       ├── components/     # Navbar, Providers, ConnectWallet
│       └── lib/            # Contract ABIs + addresses
└── foundry.toml            # Foundry config
```

## How It Works

1. **GovernanceToken (DGOV)** - ERC20 token. Your balance = your voting power.
2. **DAOTreasury** - Holds ETH. Token holders create proposals to send ETH to recipients.
3. **Voting** - YES/NO votes weighted by token balance. No double voting.
4. **Execution** - After deadline, if YES > NO, anyone can execute to send the ETH.

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) (`foundryup`)
- [Node.js](https://nodejs.org/) v18+
- A wallet with Base Sepolia ETH ([faucet](https://www.coinbase.com/faucets/base-ethereum-goerli-faucet))
- MetaMask browser extension

## Smart Contract Setup

```bash
# Install dependencies (already done if you cloned)
forge install

# Compile contracts
forge build

# Run tests
forge test -v
```

## Deploy to Base Sepolia

1. Copy the environment file and fill in your values:

```bash
cp .env.example .env
```

Edit `.env`:
```
BASE_SEPOLIA_RPC_URL=https://sepolia.base.org
PRIVATE_KEY=0xyour_private_key_here
BASESCAN_API_KEY=your_basescan_api_key_here
```

2. Deploy:

```bash
source .env

forge script script/Deploy.s.sol:DeployScript \
  --rpc-url $BASE_SEPOLIA_RPC_URL \
  --broadcast \
  --verify
```

3. Copy the deployed contract addresses from the output and update `frontend/src/lib/contracts.ts`.

## Frontend Setup

1. Install and run:

```bash
cd frontend
npm install
npm run dev
```

2. Open http://localhost:3000 and connect MetaMask.

## Testing

All tests cover core DAO functionality:

```bash
forge test -v
```

| Test | What it verifies |
|------|-----------------|
| `test_CreateProposal` | Proposal creation with correct fields |
| `test_RevertCreateProposal_NoTokens` | Non-holders can't create proposals |
| `test_VoteYes / test_VoteNo` | Voting records correct weight |
| `test_RevertDoubleVote` | Can't vote twice on same proposal |
| `test_RevertVoteAfterDeadline` | Can't vote after deadline |
| `test_ExecutePassedProposal` | ETH sent to recipient after passing |
| `test_RevertExecuteBeforeDeadline` | Can't execute during voting |
| `test_RevertExecuteFailedProposal` | Failed proposals can't execute |
| `test_RevertDoubleExecution` | Can't execute twice |
| `test_TreasuryReceivesETH` | Treasury can receive ETH |

## Frontend Pages

- **Dashboard** (`/`) - Treasury balance, total proposals, your voting power
- **Proposals** (`/proposals`) - List all proposals, vote YES/NO, execute passed proposals
- **Create Proposal** (`/create-proposal`) - Form to submit a new treasury proposal
