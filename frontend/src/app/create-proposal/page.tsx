"use client";

import { useState } from "react";
import { useWriteContract, useAccount } from "wagmi";
import { parseEther } from "viem";
import { useRouter } from "next/navigation";
import { DAO_TREASURY_ADDRESS, daoTreasuryABI } from "@/lib/contracts";

export default function CreateProposalPage() {
  const { isConnected } = useAccount();
  const router = useRouter();

  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [recipient, setRecipient] = useState("");
  const [amount, setAmount] = useState("");
  const [votingDays, setVotingDays] = useState("3");

  const { writeContract, isPending, isSuccess, error } = useWriteContract({
    mutation: {
      onSuccess: () => {
        // Redirect to proposals page after success
        setTimeout(() => router.push("/proposals"), 2000);
      },
    },
  });

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();

    // Convert voting days to seconds
    const votingPeriod = BigInt(Number(votingDays) * 86400);

    writeContract({
      address: DAO_TREASURY_ADDRESS,
      abi: daoTreasuryABI,
      functionName: "createProposal",
      args: [
        title,
        description,
        recipient as `0x${string}`,
        parseEther(amount),
        votingPeriod,
      ],
    });
  }

  if (!isConnected) {
    return (
      <div className="max-w-2xl mx-auto px-4 py-12 text-center">
        <h1 className="text-3xl font-bold mb-4">Create Proposal</h1>
        <p className="text-gray-400">
          Please connect your wallet to create a proposal.
        </p>
      </div>
    );
  }

  return (
    <div className="max-w-2xl mx-auto px-4 py-12">
      <h1 className="text-3xl font-bold mb-2">Create Proposal</h1>
      <p className="text-gray-400 mb-8">
        Propose an ETH transfer from the DAO treasury
      </p>

      <form
        onSubmit={handleSubmit}
        className="bg-gray-900 border border-gray-800 rounded-xl p-6 space-y-5"
      >
        {/* Title */}
        <div>
          <label className="block text-sm font-medium mb-1">Title</label>
          <input
            type="text"
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder="Fund community event"
            required
            className="w-full bg-gray-800 border border-gray-700 rounded-lg px-4 py-2.5 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-violet-500"
          />
        </div>

        {/* Description */}
        <div>
          <label className="block text-sm font-medium mb-1">Description</label>
          <textarea
            value={description}
            onChange={(e) => setDescription(e.target.value)}
            placeholder="Describe what this proposal is for..."
            required
            rows={3}
            className="w-full bg-gray-800 border border-gray-700 rounded-lg px-4 py-2.5 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-violet-500 resize-none"
          />
        </div>

        {/* Recipient */}
        <div>
          <label className="block text-sm font-medium mb-1">
            Recipient Address
          </label>
          <input
            type="text"
            value={recipient}
            onChange={(e) => setRecipient(e.target.value)}
            placeholder="0x..."
            required
            pattern="^0x[a-fA-F0-9]{40}$"
            title="Enter a valid Ethereum address"
            className="w-full bg-gray-800 border border-gray-700 rounded-lg px-4 py-2.5 text-white font-mono text-sm placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-violet-500"
          />
        </div>

        {/* Amount */}
        <div>
          <label className="block text-sm font-medium mb-1">
            Amount (ETH)
          </label>
          <input
            type="number"
            value={amount}
            onChange={(e) => setAmount(e.target.value)}
            placeholder="0.1"
            required
            step="any"
            min="0"
            className="w-full bg-gray-800 border border-gray-700 rounded-lg px-4 py-2.5 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-violet-500"
          />
        </div>

        {/* Voting Period */}
        <div>
          <label className="block text-sm font-medium mb-1">
            Voting Period (days)
          </label>
          <input
            type="number"
            value={votingDays}
            onChange={(e) => setVotingDays(e.target.value)}
            required
            min="1"
            max="30"
            className="w-full bg-gray-800 border border-gray-700 rounded-lg px-4 py-2.5 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-violet-500"
          />
        </div>

        {/* Submit */}
        <button
          type="submit"
          disabled={isPending}
          className="w-full py-3 bg-violet-600 hover:bg-violet-700 disabled:opacity-50 rounded-lg font-medium transition"
        >
          {isPending ? "Submitting..." : "Create Proposal"}
        </button>

        {/* Success Message */}
        {isSuccess && (
          <p className="text-green-400 text-sm text-center">
            Proposal created! Redirecting to proposals page...
          </p>
        )}

        {/* Error Message */}
        {error && (
          <p className="text-red-400 text-sm text-center">
            Error: {error.message.split("\n")[0]}
          </p>
        )}
      </form>
    </div>
  );
}
