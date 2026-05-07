"use client";

import { useReadContract, useAccount } from "wagmi";
import { formatEther } from "viem";
import {
  DAO_TREASURY_ADDRESS,
  GOVERNANCE_TOKEN_ADDRESS,
  daoTreasuryABI,
  governanceTokenABI,
} from "@/lib/contracts";

export default function Dashboard() {
  const { address, isConnected } = useAccount();

  // Read treasury ETH balance
  const { data: treasuryBalance } = useReadContract({
    address: DAO_TREASURY_ADDRESS,
    abi: daoTreasuryABI,
    functionName: "getTreasuryBalance",
  });

  // Read total proposals
  const { data: proposalCount } = useReadContract({
    address: DAO_TREASURY_ADDRESS,
    abi: daoTreasuryABI,
    functionName: "proposalCount",
  });

  // Read user's token balance
  const { data: tokenBalance } = useReadContract({
    address: GOVERNANCE_TOKEN_ADDRESS,
    abi: governanceTokenABI,
    functionName: "balanceOf",
    args: address ? [address] : undefined,
    query: { enabled: !!address },
  });

  return (
    <div className="max-w-6xl mx-auto px-4 py-12">
      <h1 className="text-3xl font-bold mb-2">Dashboard</h1>
      <p className="text-gray-400 mb-8">
        Overview of the DAO Treasury on Base Sepolia
      </p>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {/* Treasury Balance Card */}
        <div className="bg-gray-900 border border-gray-800 rounded-xl p-6">
          <p className="text-sm text-gray-400 mb-1">Treasury Balance</p>
          <p className="text-2xl font-bold">
            {treasuryBalance !== undefined
              ? `${formatEther(treasuryBalance)} ETH`
              : "---"}
          </p>
        </div>

        {/* Total Proposals Card */}
        <div className="bg-gray-900 border border-gray-800 rounded-xl p-6">
          <p className="text-sm text-gray-400 mb-1">Total Proposals</p>
          <p className="text-2xl font-bold">
            {proposalCount !== undefined ? proposalCount.toString() : "---"}
          </p>
        </div>

        {/* Your Voting Power Card */}
        <div className="bg-gray-900 border border-gray-800 rounded-xl p-6">
          <p className="text-sm text-gray-400 mb-1">Your Voting Power</p>
          <p className="text-2xl font-bold">
            {!isConnected
              ? "Connect Wallet"
              : tokenBalance !== undefined
                ? `${formatEther(tokenBalance)} DGOV`
                : "---"}
          </p>
        </div>
      </div>

      {/* Info Section */}
      <div className="mt-12 bg-gray-900 border border-gray-800 rounded-xl p-8">
        <h2 className="text-xl font-semibold mb-4">How it works</h2>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 text-gray-400">
          <div>
            <h3 className="text-white font-medium mb-2">1. Create Proposal</h3>
            <p className="text-sm">
              Token holders can propose ETH transfers from the treasury to any
              address.
            </p>
          </div>
          <div>
            <h3 className="text-white font-medium mb-2">2. Vote</h3>
            <p className="text-sm">
              DGOV holders vote YES or NO. Your token balance is your voting
              weight.
            </p>
          </div>
          <div>
            <h3 className="text-white font-medium mb-2">3. Execute</h3>
            <p className="text-sm">
              After the deadline, if YES votes exceed NO votes, anyone can
              execute the proposal.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
