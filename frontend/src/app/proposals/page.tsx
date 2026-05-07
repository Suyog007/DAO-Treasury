"use client";

import { useReadContract, useReadContracts, useWriteContract, useAccount } from "wagmi";
import { formatEther } from "viem";
import { DAO_TREASURY_ADDRESS, daoTreasuryABI } from "@/lib/contracts";

export default function ProposalsPage() {
  const { address } = useAccount();

  // Get total proposal count
  const { data: proposalCount } = useReadContract({
    address: DAO_TREASURY_ADDRESS,
    abi: daoTreasuryABI,
    functionName: "proposalCount",
  });

  const count = proposalCount ? Number(proposalCount) : 0;

  // Fetch all proposals in one multicall
  const { data: proposalsData, refetch } = useReadContracts({
    contracts: Array.from({ length: count }, (_, i) => ({
      address: DAO_TREASURY_ADDRESS,
      abi: daoTreasuryABI,
      functionName: "getProposal" as const,
      args: [BigInt(i + 1)],
    })),
    query: { enabled: count > 0 },
  });

  const { writeContract, isPending } = useWriteContract({
    mutation: {
      onSuccess: () => {
        // Refetch proposals after a successful transaction
        setTimeout(() => refetch(), 2000);
      },
    },
  });

  function handleVote(proposalId: bigint, support: boolean) {
    writeContract({
      address: DAO_TREASURY_ADDRESS,
      abi: daoTreasuryABI,
      functionName: "vote",
      args: [proposalId, support],
    });
  }

  function handleExecute(proposalId: bigint) {
    writeContract({
      address: DAO_TREASURY_ADDRESS,
      abi: daoTreasuryABI,
      functionName: "executeProposal",
      args: [proposalId],
    });
  }

  return (
    <div className="max-w-6xl mx-auto px-4 py-12">
      <h1 className="text-3xl font-bold mb-2">Proposals</h1>
      <p className="text-gray-400 mb-8">
        View and vote on treasury proposals
      </p>

      {count === 0 ? (
        <div className="bg-gray-900 border border-gray-800 rounded-xl p-8 text-center text-gray-400">
          No proposals yet. Be the first to create one!
        </div>
      ) : (
        <div className="space-y-4">
          {proposalsData?.map((result, index) => {
            if (result.status !== "success") return null;
            const p = result.result as {
              id: bigint;
              title: string;
              description: string;
              recipient: string;
              amount: bigint;
              deadline: bigint;
              yesVotes: bigint;
              noVotes: bigint;
              executed: boolean;
            };

            const now = BigInt(Math.floor(Date.now() / 1000));
            const isActive = now < p.deadline;
            const passed = p.yesVotes > p.noVotes;
            const canExecute = !isActive && passed && !p.executed;

            return (
              <ProposalCard
                key={index}
                proposal={p}
                isActive={isActive}
                passed={passed}
                canExecute={canExecute}
                isPending={isPending}
                onVote={handleVote}
                onExecute={handleExecute}
                userAddress={address}
              />
            );
          })}
        </div>
      )}
    </div>
  );
}

function ProposalCard({
  proposal: p,
  isActive,
  passed,
  canExecute,
  isPending,
  onVote,
  onExecute,
  userAddress,
}: {
  proposal: {
    id: bigint;
    title: string;
    description: string;
    recipient: string;
    amount: bigint;
    deadline: bigint;
    yesVotes: bigint;
    noVotes: bigint;
    executed: boolean;
  };
  isActive: boolean;
  passed: boolean;
  canExecute: boolean;
  isPending: boolean;
  onVote: (id: bigint, support: boolean) => void;
  onExecute: (id: bigint) => void;
  userAddress: string | undefined;
}) {
  // Check if user has already voted
  const { data: voted } = useReadContract({
    address: DAO_TREASURY_ADDRESS,
    abi: daoTreasuryABI,
    functionName: "hasVoted",
    args: userAddress ? [p.id, userAddress as `0x${string}`] : undefined,
    query: { enabled: !!userAddress },
  });

  const deadlineDate = new Date(Number(p.deadline) * 1000);

  let statusLabel: string;
  let statusColor: string;
  if (p.executed) {
    statusLabel = "Executed";
    statusColor = "text-blue-400";
  } else if (isActive) {
    statusLabel = "Active";
    statusColor = "text-green-400";
  } else if (passed) {
    statusLabel = "Passed";
    statusColor = "text-yellow-400";
  } else {
    statusLabel = "Failed";
    statusColor = "text-red-400";
  }

  return (
    <div className="bg-gray-900 border border-gray-800 rounded-xl p-6">
      <div className="flex items-start justify-between mb-3">
        <div>
          <div className="flex items-center gap-3 mb-1">
            <span className="text-gray-500 text-sm">#{p.id.toString()}</span>
            <h3 className="text-lg font-semibold">{p.title}</h3>
          </div>
          <p className="text-gray-400 text-sm">{p.description}</p>
        </div>
        <span className={`text-sm font-medium ${statusColor}`}>
          {statusLabel}
        </span>
      </div>

      <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mt-4 text-sm">
        <div>
          <p className="text-gray-500">Recipient</p>
          <p className="font-mono text-xs truncate">{p.recipient}</p>
        </div>
        <div>
          <p className="text-gray-500">Amount</p>
          <p>{formatEther(p.amount)} ETH</p>
        </div>
        <div>
          <p className="text-gray-500">Deadline</p>
          <p>{deadlineDate.toLocaleString()}</p>
        </div>
        <div>
          <p className="text-gray-500">Votes</p>
          <p>
            <span className="text-green-400">
              {formatEther(p.yesVotes)} YES
            </span>
            {" / "}
            <span className="text-red-400">{formatEther(p.noVotes)} NO</span>
          </p>
        </div>
      </div>

      {/* Action Buttons */}
      <div className="flex gap-3 mt-4">
        {isActive && !voted && userAddress && (
          <>
            <button
              onClick={() => onVote(p.id, true)}
              disabled={isPending}
              className="px-4 py-2 bg-green-600 hover:bg-green-700 disabled:opacity-50 rounded-lg text-sm font-medium transition"
            >
              Vote YES
            </button>
            <button
              onClick={() => onVote(p.id, false)}
              disabled={isPending}
              className="px-4 py-2 bg-red-600 hover:bg-red-700 disabled:opacity-50 rounded-lg text-sm font-medium transition"
            >
              Vote NO
            </button>
          </>
        )}
        {voted && (
          <span className="text-gray-500 text-sm py-2">
            You already voted on this proposal
          </span>
        )}
        {canExecute && (
          <button
            onClick={() => onExecute(p.id)}
            disabled={isPending}
            className="px-4 py-2 bg-violet-600 hover:bg-violet-700 disabled:opacity-50 rounded-lg text-sm font-medium transition"
          >
            Execute Proposal
          </button>
        )}
      </div>
    </div>
  );
}
